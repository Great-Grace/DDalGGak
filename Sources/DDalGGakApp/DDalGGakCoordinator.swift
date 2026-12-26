import DDalGGakCore
import DDalGGakMac
import SwiftUI

@MainActor
final class DDalGGakCoordinator: ObservableObject {
    @Published var selectedProfileID: String {
        didSet {
            guard selectedProfileID != oldValue else { return }
            normalizeSelectedProfileIfNeeded()
            persistSettings()
        }
    }
    @Published private(set) var permissionStatus: KeyboardPermissionStatus = .unknown
    /// What the user must do next; `.ready` once listening (or before the first attempt).
    @Published private(set) var permissionStep: KeyboardPermissionStep = .ready
    /// The single on/off switch: turning it on starts listening, turning it off stops.
    @Published var isEnabled: Bool {
        didSet {
            guard isEnabled != oldValue else { return }
            player?.setActive(isEnabled)
            persistSettings()
            if isEnabled {
                startMonitoring()
            } else {
                stopMonitoring()
            }
        }
    }
    @Published var variationIntensity: Double {
        didSet {
            guard variationIntensity != oldValue else { return }
            player?.variationIntensity = variationIntensity
            if !isScrubbing {
                persistSettings()
            }
        }
    }
    @Published var volume: Double {
        didSet {
            guard volume != oldValue else { return }
            player?.volume = Float(volume)
            if !isScrubbing {
                persistSettings()
            }
        }
    }
    @Published private(set) var statusText: String = String(localized: "Ready")

    private let permissionPolicy = KeyboardMonitoringPermissionPolicy()
    private let permissionClient = AccessibilityPermissionClient()
    private let settingsStore: SettingsStoring
    private var player: AVAudioEngineKeySoundPlayer?
    private var engine: KeySoundEngine?
    private var monitor: GlobalKeyboardMonitor?
    private var permissionWatcher: Task<Void, Never>?
    private var isScrubbing = false

    var selectedProfile: SoundProfile {
        SoundProfileCatalog.resolve(id: selectedProfileID)
    }

    var needsKeyboardPermission: Bool {
        permissionStep != .ready
    }

    var isMonitoring: Bool {
        monitor != nil
    }

    init(
        settingsStore: SettingsStoring? = nil,
        makeAudioEngine: (() -> KeySoundEngine?)? = nil
    ) {
        let resolvedSettingsStore = settingsStore ?? Self.defaultSettingsStore()
        self.settingsStore = resolvedSettingsStore

        let settings = (try? resolvedSettingsStore.load()) ?? .defaultValue
        selectedProfileID = SoundProfileCatalog.resolve(id: settings.selectedProfileID).id
        isEnabled = settings.isEnabled
        variationIntensity = settings.variationIntensity
        volume = settings.volume

        if let makeAudioEngine {
            engine = makeAudioEngine()
        } else {
            do {
                let player = try AVAudioEngineKeySoundPlayer()
                player.volume = Float(settings.volume)
                player.variationIntensity = settings.variationIntensity
                self.player = player
                engine = KeySoundEngine(player: player)
                statusText = String(localized: "Ready")
            } catch {
                statusText = String(localized: "Audio unavailable: \(error.localizedDescription)")
            }
        }
    }

    /// Called once at app launch: resumes listening if the user left sounds on.
    func launch() {
        permissionStatus = permissionClient.status()
        player?.setActive(isEnabled)
        if isEnabled {
            startMonitoring()
        } else {
            statusText = String(localized: "Paused")
        }
    }

    /// Defers disk writes while a slider is being dragged, flushing once editing ends.
    func setScrubbing(_ scrubbing: Bool) {
        let wasScrubbing = isScrubbing
        isScrubbing = scrubbing
        if wasScrubbing && !scrubbing {
            persistSettings()
        }
    }

    /// "Check permission" button: prompts for whatever is missing and opens the right settings pane.
    func retryPermission() {
        startMonitoring(prompt: true)
        if needsKeyboardPermission {
            permissionClient.openSettings(for: permissionStep)
        }
    }

    /// Tries to listen with the permissions macOS grants right now.
    /// Input Monitoring is enough for a listen-only tap; Accessibility is requested only if the tap fails.
    private func startMonitoring(prompt: Bool = true) {
        permissionStatus = permissionClient.status()
        guard monitor == nil else {
            permissionStep = .ready
            statusText = String(localized: "Listening")
            return
        }

        var tapFailed = false
        if permissionStatus.inputMonitoring {
            let monitor = GlobalKeyboardMonitor { [weak self] event in
                MainActor.assumeIsolated {
                    self?.handle(event: event)
                }
            }
            do {
                try monitor.start()
                self.monitor = monitor
            } catch {
                tapFailed = true
            }
        }

        permissionStep = permissionPolicy.nextStep(for: permissionStatus, tapFailed: tapFailed)
        switch permissionStep {
        case .ready:
            stopWatchingForPermission()
            statusText = String(localized: "Listening")
        case .needsInputMonitoring:
            if prompt { permissionClient.requestInputMonitoring() }
            statusText = String(localized: "Turn on Input Monitoring for DDalGGak")
            watchForPermission()
        case .needsAccessibility:
            if prompt { permissionClient.requestAccessibility() }
            statusText = String(localized: "Also turn on Accessibility for DDalGGak")
            watchForPermission()
        case .needsRelaunch:
            stopWatchingForPermission()
            statusText = String(localized: "Quit and reopen DDalGGak to finish enabling permissions")
        }
    }

    private func stopMonitoring() {
        stopWatchingForPermission()
        monitor?.stop()
        monitor = nil
        permissionStep = .ready
        statusText = String(localized: "Paused")
    }

    /// Polls (without prompting) while the user is in System Settings, then starts automatically.
    private func watchForPermission() {
        guard permissionWatcher == nil else { return }
        permissionWatcher = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(2))
                guard let self, !Task.isCancelled else { return }
                let latest = self.permissionClient.status()
                guard latest != self.permissionStatus else { continue }
                self.permissionWatcher = nil
                if self.isEnabled {
                    self.startMonitoring(prompt: false)
                } else {
                    self.permissionStatus = latest
                }
                return
            }
        }
    }

    private func stopWatchingForPermission() {
        permissionWatcher?.cancel()
        permissionWatcher = nil
    }

    private func normalizeSelectedProfileIfNeeded() {
        let resolvedID = SoundProfileCatalog.resolve(id: selectedProfileID).id
        guard resolvedID != selectedProfileID else {
            return
        }
        selectedProfileID = resolvedID
    }

    private func persistSettings() {
        do {
            try settingsStore.save(DDalGGakSettings(
                selectedProfileID: selectedProfileID,
                isEnabled: isEnabled,
                variationIntensity: variationIntensity,
                volume: volume
            ))
        } catch {
            statusText = String(localized: "Unable to save settings: \(error.localizedDescription)")
        }
    }

    private static func defaultSettingsStore() -> SettingsStoring {
        MigratingJSONSettingsStore(
            primaryURL: defaultSettingsURL(applicationName: "DDalGGak"),
            legacyURL: defaultSettingsURL(applicationName: "KeyCap")
        )
    }

    private static func defaultSettingsURL(applicationName: String) -> URL {
        let baseURL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support")
        return baseURL
            .appendingPathComponent(applicationName, isDirectory: true)
            .appendingPathComponent("settings.json")
    }

    private func handle(event: KeyPressEvent) {
        guard isEnabled, let engine else {
            return
        }
        _ = engine.handle(event: event, selectedProfileID: selectedProfileID)
    }
}
