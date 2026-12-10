import AppKit
import Observation
import SwiftUI

@Observable final class SparkleUpdateState {
    enum Stage: Equatable {
        case idle
        case checking
        case available(version: String, build: String?, notes: String)
        case downloading(version: String, progress: Double?)
        case extracting(version: String, progress: Double)
        case readyToInstall(version: String)
        case installing(version: String)
        case upToDate
        case error(String)
    }

    var stage: Stage = .idle
    @ObservationIgnored var onInstall: (() -> Void)?
    @ObservationIgnored var onSkip: (() -> Void)?
    @ObservationIgnored var onLater: (() -> Void)?
    @ObservationIgnored var onCancel: (() -> Void)?
    @ObservationIgnored var onInstallAndRelaunch: (() -> Void)?
    @ObservationIgnored var onClose: (() -> Void)?
}

final class UpdateWindowController: NSWindowController, NSWindowDelegate {
    let state: SparkleUpdateState

    init(state: SparkleUpdateState) {
        self.state = state
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 460, height: 310),
            styleMask: [.titled, .closable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        panel.appearance = NSAppearance(named: .darkAqua)
        panel.backgroundColor = .windowBackgroundColor
        panel.title = "Software Update"
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false
        panel.level = .floating
        super.init(window: panel)
        panel.delegate = self
        panel.contentView = NSHostingView(rootView: UpdateWindowView(state: state, closeWindow: { [weak self] in
            self?.window?.close()
        }))
        panel.center()
    }

    required init?(coder: NSCoder) { nil }

    func present() {
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }

    func dismissSilently() {
        let previousClose = state.onClose
        state.onClose = nil
        window?.orderOut(nil)
        state.onClose = previousClose
    }

    func windowWillClose(_ notification: Notification) {
        state.onClose?()
    }
}

private struct UpdateWindowView: View {
    @Bindable var state: SparkleUpdateState
    let closeWindow: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 14) {
                Image(nsImage: NSApp.applicationIconImage)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 48, height: 48)
                VStack(alignment: .leading, spacing: 3) {
                    Text(heading)
                        .font(.system(size: 16, weight: .semibold))
                    Text(subheading)
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
            .padding(.top, 14)

            content
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

            Divider()

            HStack(spacing: 10) {
                footerButtons
            }
        }
        .padding(20)
        .frame(width: 460, height: 310)
        .background(Color(nsColor: .windowBackgroundColor))
        .preferredColorScheme(.dark)
    }

    private var heading: String {
        switch state.stage {
        case .idle, .checking: "Checking for Updates…"
        case .available(let version, _, _): "Lola Player \(version) is Available"
        case .downloading(let version, _): "Downloading Lola Player \(version)…"
        case .extracting(let version, _): "Preparing Lola Player \(version)…"
        case .readyToInstall(let version): "Ready to Install \(version)"
        case .installing(let version): "Installing Lola Player \(version)…"
        case .upToDate: "You’re Up to Date"
        case .error: "Update Check Failed"
        }
    }

    private var subheading: String {
        let current = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "Development"
        switch state.stage {
        case .available(_, let build, _):
            if let build, !build.isEmpty {
                return "Current version: \(current) · New build: \(build)"
            }
            return "Current version: \(current)"
        case .downloading: return "Downloading verified update package"
        case .extracting: return "Applying update archive"
        case .readyToInstall: return "Lola Player will relaunch to finish updating"
        case .installing: return "Please wait while Lola Player restarts"
        case .upToDate: return "Lola Player \(current) is the latest version."
        case .checking, .idle: return "Contacting GitHub Releases"
        case .error: return "Current version: \(current)"
        }
    }

    @ViewBuilder
    private var content: some View {
        switch state.stage {
        case .idle, .checking:
            VStack(spacing: 12) {
                ProgressView()
                Text("Looking for a newer release…")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

        case .available(_, _, let notes):
            ScrollView {
                Text(notes.isEmpty ? "A new version of Lola Player is ready to download and install." : notes)
                    .font(.system(size: 12))
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textSelection(.enabled)
                    .padding(10)
            }
            .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(.primary.opacity(0.08), lineWidth: 1))

        case .downloading(_, let progress):
            VStack(alignment: .leading, spacing: 10) {
                if let progress {
                    ProgressView(value: progress, total: 1)
                    Text("\(Int((progress * 100).rounded()))% downloaded")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    ProgressView()
                        .progressViewStyle(.linear)
                    Text("Connecting…")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)

        case .extracting(_, let progress):
            VStack(alignment: .leading, spacing: 10) {
                ProgressView(value: progress, total: 1)
                Text("\(Int((progress * 100).rounded()))% extracted")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)

        case .readyToInstall:
            Text("The update has been verified and is ready. Click Install and Relaunch to apply it now.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)

        case .installing:
            VStack(spacing: 12) {
                ProgressView()
                Text("Installing update…")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

        case .upToDate:
            Text("There is no new update available. You are on the latest version of Lola Player.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)

        case .error(let message):
            Text(message)
                .font(.callout)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }

    @ViewBuilder
    private var footerButtons: some View {
        switch state.stage {
        case .idle, .checking, .downloading:
            Spacer()
            Button("Cancel") {
                state.onCancel?()
                closeWindow()
            }

        case .available:
            Button("Skip This Version") {
                state.onSkip?()
                closeWindow()
            }
            Spacer()
            Button("Remind Me Later") {
                state.onLater?()
                closeWindow()
            }
            Button("Install Update") {
                state.onInstall?()
            }
            .keyboardShortcut(.defaultAction)

        case .extracting, .installing:
            Spacer()

        case .readyToInstall:
            Spacer()
            Button("Later") {
                state.onLater?()
                closeWindow()
            }
            Button("Install and Relaunch") {
                state.onInstallAndRelaunch?()
            }
            .keyboardShortcut(.defaultAction)

        case .upToDate, .error:
            Spacer()
            Button("OK") {
                closeWindow()
            }
            .keyboardShortcut(.defaultAction)
        }
    }
}
