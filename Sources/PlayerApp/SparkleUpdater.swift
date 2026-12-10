import AppKit
import Foundation
import PlayerCore

#if LOLA_SPARKLE
import Sparkle

@MainActor
final class SparkleUpdaterController: NSObject, SPUUpdaterDelegate, SPUUserDriver {
    private weak var model: PlayerModel?
    private var updater: SPUUpdater?
    private let state = SparkleUpdateState()
    private var windowController: UpdateWindowController?
    private let choiceCoordinator = SparkleReplyCoordinator<SPUUserUpdateChoice>()
    private var expectedDownloadBytes: UInt64 = 0
    private var receivedDownloadBytes: UInt64 = 0
    private var activeVersion = ""
    private var userInitiated = false
    private(set) var isActive = false

    func configure(model: PlayerModel) {
        self.model = model
        guard updater == nil else { return }
        guard !CommandLine.arguments.contains("--smoke-test") else { return }
        let publicKey = Bundle.main.object(forInfoDictionaryKey: "SUPublicEDKey") as? String
        guard SparkleFeedConfiguration.hasConfiguredPublicKey(publicKey) else { return }

        state.onInstall = { [weak self] in
            self?.choiceCoordinator.respond(.install)
        }
        state.onSkip = { [weak self] in
            self?.choiceCoordinator.respond(.skip)
            self?.model?.dismissUpdate()
        }
        state.onLater = { [weak self] in
            self?.choiceCoordinator.respond(.dismiss)
        }
        state.onCancel = { [weak self] in
            self?.choiceCoordinator.cancel()
        }
        state.onInstallAndRelaunch = { [weak self] in
            self?.choiceCoordinator.respond(.install)
        }
        state.onClose = { [weak self] in
            guard let self else { return }
            _ = self.choiceCoordinator.respond(.dismiss)
            _ = self.choiceCoordinator.cancel()
        }

        let instance = SPUUpdater(hostBundle: .main, applicationBundle: .main, userDriver: self, delegate: self)
        instance.automaticallyChecksForUpdates = model.automaticUpdateChecks
        instance.automaticallyDownloadsUpdates = model.automaticUpdateDownloads
        instance.updateCheckInterval = model.updateCheckInterval.seconds
        do {
            try instance.start()
            updater = instance
            isActive = true
        } catch {
            NSLog("Sparkle updater failed to start: %@", error.localizedDescription)
            isActive = false
        }
    }

    func syncAutomaticChecks(_ enabled: Bool) {
        updater?.automaticallyChecksForUpdates = enabled
    }

    func syncAutomaticDownloads(_ enabled: Bool) {
        updater?.automaticallyDownloadsUpdates = enabled
    }

    func syncCheckInterval(_ interval: TimeInterval) {
        updater?.updateCheckInterval = interval
    }

    func checkForUpdates(manual: Bool) {
        guard let updater, isActive else { return }
        userInitiated = manual
        if manual {
            if updater.sessionInProgress {
                model?.updateAvailability = .checking
                model?.updateCheckStatus = "Checking for updates…"
                state.stage = .checking
                ensureWindow().present()
            } else {
                updater.checkForUpdates()
            }
        } else {
            updater.checkForUpdatesInBackground()
        }
    }

    private func ensureWindow() -> UpdateWindowController {
        if let windowController { return windowController }
        let controller = UpdateWindowController(state: state)
        windowController = controller
        return controller
    }

    // MARK: - SPUUpdaterDelegate

    nonisolated func feedURLString(for updater: SPUUpdater) -> String? {
        let bundleFeed = Bundle.main.object(forInfoDictionaryKey: "SUFeedURL") as? String
        return SparkleFeedConfiguration.resolvedFeedURL(
            environment: ProcessInfo.processInfo.environment,
            bundleFeedURL: bundleFeed
        )
    }

    // MARK: - SPUUserDriver

    func show(_ request: SPUUpdatePermissionRequest, reply: @escaping (SUUpdatePermissionResponse) -> Void) {
        let enabled = model?.automaticUpdateChecks ?? true
        reply(SUUpdatePermissionResponse(automaticUpdateChecks: enabled, sendSystemProfile: false))
    }

    func showUserInitiatedUpdateCheck(cancellation: @escaping () -> Void) {
        userInitiated = true
        choiceCoordinator.clear()
        choiceCoordinator.setCancellation(cancellation)
        model?.updateAvailability = .checking
        model?.updateCheckStatus = "Checking for updates…"
        state.stage = .checking
        ensureWindow().present()
    }

    func showUpdateFound(with appcastItem: SUAppcastItem, state updateState: SPUUserUpdateState, reply: @escaping (SPUUserUpdateChoice) -> Void) {
        choiceCoordinator.clear()
        choiceCoordinator.setHandler(reply)

        let version = appcastItem.displayVersionString
        let build = appcastItem.versionString
        activeVersion = version
        let notes = SparkleReleaseNotesFormatter.normalize(appcastItem.itemDescription)
        let releaseURL = appcastItem.infoURL ?? URL(string: "https://github.com/mrkheradmand/LolaPlayer/releases/latest")!
        let release = ReleaseUpdate(version: version, releaseURL: releaseURL)

        model?.updateAvailability = .available(release)
        model?.updateCheckStatus = "Lola Player \(version) is available."
        if userInitiated || UserDefaults.standard.string(forKey: "dismissedUpdateVersion") != version {
            model?.availableUpdate = release
        }

        state.stage = .available(version: version, build: build, notes: notes)
        ensureWindow().present()
    }

    func showUpdateReleaseNotes(with downloadData: SPUDownloadData) {
        guard case .available(let version, let build, _) = state.stage,
              let raw = String(data: downloadData.data, encoding: .utf8) else { return }
        let normalized = SparkleReleaseNotesFormatter.normalize(raw)
        if !normalized.isEmpty {
            state.stage = .available(version: version, build: build, notes: normalized)
        }
    }

    func showUpdateReleaseNotesFailedToDownloadWithError(_ error: Error) {}

    func showUpdateNotFoundWithError(_ error: Error, acknowledgement: @escaping () -> Void) {
        choiceCoordinator.clear()
        acknowledgement()
        model?.availableUpdate = nil
        model?.updateAvailability = .current
        model?.updateCheckStatus = "You’re up to date."
        if userInitiated {
            state.stage = .upToDate
            ensureWindow().present()
        }
        userInitiated = false
    }

    func showUpdaterError(_ error: Error, acknowledgement: @escaping () -> Void) {
        choiceCoordinator.clear()
        acknowledgement()
        let message = error.localizedDescription
        model?.updateAvailability = .failed
        model?.updateCheckStatus = "Couldn’t check for updates. \(message)"
        if userInitiated {
            state.stage = .error(message)
            ensureWindow().present()
        }
        userInitiated = false
    }

    func showDownloadInitiated(cancellation: @escaping () -> Void) {
        expectedDownloadBytes = 0
        receivedDownloadBytes = 0
        choiceCoordinator.clear()
        choiceCoordinator.setCancellation(cancellation)
        state.stage = .downloading(version: activeVersion, progress: nil)
        ensureWindow().present()
    }

    func showDownloadDidReceiveExpectedContentLength(_ expectedContentLength: UInt64) {
        expectedDownloadBytes = expectedContentLength
        if expectedContentLength > 0 {
            let fraction = min(1.0, Double(receivedDownloadBytes) / Double(expectedContentLength))
            state.stage = .downloading(version: activeVersion, progress: fraction)
        }
    }

    func showDownloadDidReceiveData(ofLength length: UInt64) {
        receivedDownloadBytes += length
        let fraction: Double? = expectedDownloadBytes > 0
            ? min(1.0, Double(receivedDownloadBytes) / Double(expectedDownloadBytes))
            : nil
        state.stage = .downloading(version: activeVersion, progress: fraction)
    }

    func showDownloadDidStartExtractingUpdate() {
        choiceCoordinator.clear()
        state.stage = .extracting(version: activeVersion, progress: 0)
    }

    func showExtractionReceivedProgress(_ progress: Double) {
        state.stage = .extracting(version: activeVersion, progress: min(1.0, max(0.0, progress)))
    }

    func showReady(toInstallAndRelaunch reply: @escaping (SPUUserUpdateChoice) -> Void) {
        choiceCoordinator.clear()
        choiceCoordinator.setHandler(reply)
        state.stage = .readyToInstall(version: activeVersion)
        ensureWindow().present()
    }

    func showInstallingUpdate(withApplicationTerminated applicationTerminated: Bool, retryTerminatingApplication: @escaping () -> Void) {
        choiceCoordinator.clear()
        state.stage = .installing(version: activeVersion)
        ensureWindow().present()
    }

    func showUpdateInstalledAndRelaunched(_ relaunched: Bool, acknowledgement: @escaping () -> Void) {
        choiceCoordinator.clear()
        acknowledgement()
        windowController?.dismissSilently()
    }

    func showUpdateInFocus() {
        ensureWindow().present()
    }

    func dismissUpdateInstallation() {
        choiceCoordinator.clear()
        if model?.updateAvailability == .checking {
            model?.updateAvailability = .notChecked
            model?.updateCheckStatus = "Update check cancelled."
        }
        switch state.stage {
        case .upToDate, .error:
            break
        default:
            windowController?.dismissSilently()
        }
        userInitiated = false
    }
}

#else

@MainActor
final class SparkleUpdaterController {
    let isActive = false
    func configure(model: PlayerModel) {}
    func syncAutomaticChecks(_ enabled: Bool) {}
    func syncAutomaticDownloads(_ enabled: Bool) {}
    func syncCheckInterval(_ interval: TimeInterval) {}
    func checkForUpdates(manual: Bool) {}
}

#endif
