import DDalGGakCore
import DDalGGakMac
import SwiftUI

@MainActor
final class DDalGGakCoordinator: ObservableObject {
    @Published var selectedProfileID: String {
        didSet {
            normalizeSelectedProfileIfNeeded()
            persistSettings()
        }
    }
    @Published private(set) var keyboardPermission: KeyboardMonitoringPermission = .unknown
    /// The single on/off switch: turning it on starts listening, turning it off stops.
    @Published var isEnabled: Bool {
        didSet {
            guard isEnabled != oldValue else { return }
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
            player?.variationIntensity = variationIntensity
            persistSettings()
        }
    }
    @Published var volume: Double {
        didSet {
            player?.volume = Float(volume)
            persistSettings()
        }
    }
    @Published private(set) var statusText: String = "Ready"

    private let permissionPolicy = KeyboardMonitoringPermissionPolicy()
    private let permissionClient = AccessibilityPermissionClient()
    private let settingsStore: SettingsStoring
    private var player: AVAudioEngineKeySoundPlayer?
    private var engine: KeySoundEngine?
    private var monitor: GlobalKeyboardMonitor?
    private var permissionWatcher: Task<Void, Never>?

    var selectedProfile: SoundProfile {
        SoundProfileCatalog.resolve(id: selectedProfileID)
    }

    var needsKeyboardPermission: Bool {
        permissionPolicy.requiresUserApproval(for: keyboardPermission)
    }

    var permissionMessage: String {
        KeyboardMonitoringPermissionGuidance(permission: keyboardPermission).message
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
                statusText = "Ready"
            } catch {
                statusText = "Audio unavailable: \(error.localizedDescription)"
            }
        }
    }

    /// Called once at app launch: resumes listening if the user left sounds on.
    func launch() {
        refreshPermission(promptIfNeeded: false)
        if isEnabled {
            startMonitoring()
        } else {
            statusText = "Paused"
        }
    }

    func refreshPermission(promptIfNeeded: Bool) {
        keyboardPermission = permissionClient.currentPermission(promptIfNeeded: promptIfNeeded)
    }

    /// Re-checks permissions (prompting if needed) and starts listening when they are granted.
    func retryPermission() {
        refreshPermission(promptIfNeeded: true)
        if isEnabled {
            startMonitoring()
        }
    }

    private func startMonitoring() {
        refreshPermission(promptIfNeeded: true)
        guard !needsKeyboardPermission else {
            statusText = "Waiting for permission"
            watchForPermission()
            return
        }
        stopWatchingForPermission()
        guard monitor == nil else {
            statusText = "Listening"
            return
        }

        let monitor = GlobalKeyboardMonitor { [weak self] event in
            MainActor.assumeIsolated {
                self?.handle(event: event)
            }
        }
        do {
            try monitor.start()
            self.monitor = monitor
            statusText = "Listening"
        } catch {
            // Input Monitoring changes often only apply after the app is relaunched.
            statusText = "Quit and reopen DDalGGak to finish enabling permissions"
        }
    }

    private func stopMonitoring() {
        stopWatchingForPermission()
        monitor?.stop()
        monitor = nil
        statusText = "Paused"
    }

    /// Polls (without prompting) while the user is in System Settings, then starts automatically.
    private func watchForPermission() {
        guard permissionWatcher == nil else { return }
        permissionWatcher = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(2))
                guard let self, !Task.isCancelled else { return }
                self.refreshPermission(promptIfNeeded: false)
                if !self.needsKeyboardPermission {
                    self.permissionWatcher = nil
                    if self.isEnabled {
                        self.startMonitoring()
                    }
                    return
                }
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
            statusText = "Unable to save settings: \(error.localizedDescription)"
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
