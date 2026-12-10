import AppKit
import Foundation
import PlayerCore

extension PlayerModel {
    func startAutomaticUpdateChecks(onLaunch: Bool = false) {
        automaticUpdateTask?.cancel()
        automaticUpdateTask = nil
        sparkleUpdater.configure(model: self)
        if sparkleUpdater.isActive {
            sparkleUpdater.syncAutomaticChecks(automaticUpdateChecks)
            sparkleUpdater.syncAutomaticDownloads(automaticUpdateDownloads)
            sparkleUpdater.syncCheckInterval(updateCheckInterval.seconds)
            if onLaunch && checkUpdatesOnAppOpen {
                sparkleUpdater.checkForUpdates(manual: false)
            }
            return
        }
        guard automaticUpdateChecks || (onLaunch && checkUpdatesOnAppOpen),
              !CommandLine.arguments.contains("--smoke-test") else { return }
        let interval = updateCheckInterval.seconds
        let previousCheck = updateCheckTask
        automaticUpdateTask = Task { [weak self] in
            await previousCheck?.value
            var checkNow = onLaunch && (self?.checkUpdatesOnAppOpen == true)
            while !Task.isCancelled {
                if checkNow {
                    self?.checkForUpdates(manual: false)
                }
                guard self?.automaticUpdateChecks == true else { return }
                checkNow = true
                do { try await Task.sleep(for: .seconds(interval)) }
                catch { return }
            }
        }
    }

    func checkForUpdates(manual: Bool = true) {
        sparkleUpdater.configure(model: self)
        if sparkleUpdater.isActive {
            sparkleUpdater.checkForUpdates(manual: manual)
            return
        }
        guard updateCheckTask == nil else { return }
        guard let currentVersion = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String else {
            updateAvailability = .failed
            updateCheckStatus = "Build the app bundle to check for updates."
            return
        }
        updateAvailability = .checking
        updateCheckStatus = "Checking GitHub for updates…"
        updateCheckTask = Task { [weak self] in
            let configuration = URLSessionConfiguration.ephemeral
            configuration.httpCookieStorage = nil
            configuration.urlCredentialStorage = nil
            let session = URLSession(configuration: configuration)
            defer { session.invalidateAndCancel(); self?.updateCheckTask = nil }
            do {
                let update = try await UpdateChecker.check(currentVersion: currentVersion, session: session)
                try Task.checkCancellation()
                guard let self, manual || self.automaticUpdateChecks else { return }
                if let update {
                    self.updateAvailability = .available(update)
                    self.updateCheckStatus = "Lola Player \(update.version) is available."
                    if manual || UserDefaults.standard.string(forKey: "dismissedUpdateVersion") != update.version {
                        self.availableUpdate = update
                    }
                } else {
                    self.availableUpdate = nil
                    self.updateAvailability = .current
                    self.updateCheckStatus = "You’re up to date."
                }
            } catch {
                guard !Task.isCancelled else { return }
                self?.updateAvailability = .failed
                self?.updateCheckStatus = "Couldn’t check for updates. \(error.localizedDescription)"
            }
        }
    }

    func dismissUpdate() {
        if let update = availableUpdate {
            UserDefaults.standard.set(update.version, forKey: "dismissedUpdateVersion")
        }
        availableUpdate = nil
    }

    func openUpdateRelease() {
        if sparkleUpdater.isActive {
            sparkleUpdater.checkForUpdates(manual: true)
            return
        }
        guard let update = availableUpdate else { return }
        NSWorkspace.shared.open(update.releaseURL)
    }
}
