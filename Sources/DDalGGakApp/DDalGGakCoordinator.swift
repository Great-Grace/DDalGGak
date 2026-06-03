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
    @Published var keyboardPermission: KeyboardMonitoringPermission = .unknown
    @Published var isEnabled: Bool {
        didSet {
            persistSettings()
            if isEnabled {
                startMonitoring()
            } else {
                stopMonitoring()
            }
        }
    }
    @Published var isUpdating: Bool = false
    @Published var statusText: String = "Ready"
    @Published var lastScheduleLatencyMilliseconds: Double?

    private let permissionPolicy = KeyboardMonitoringPermissionPolicy()
    private let permissionClient: any KeyboardPermissionChecking
    private let settingsStore: SettingsStoring
    private let releaseUpdater: ReleaseUpdater
    private var isRestoringSettings = false
    private var player: (any KeySoundPlaying)?
    private var engine: KeySoundEngine?
    private var monitor: GlobalKeyboardMonitor?
    private var lastFeedbackUpdateTime: TimeInterval = 0
    private let feedbackUpdateInterval: TimeInterval = 0.12

    var selectedProfile: SoundProfile {
        SoundProfileCatalog.builtIn.first { $0.id == selectedProfileID } ?? SoundProfileCatalog.builtIn[0]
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
        makeAudioEngine: (() -> KeySoundEngine?)? = nil,
        releaseUpdater: ReleaseUpdater = ReleaseUpdater(),
        permissionClient: any KeyboardPermissionChecking = AccessibilityPermissionClient()
    ) {
        let resolvedSettingsStore = settingsStore ?? Self.defaultSettingsStore()
        self.settingsStore = resolvedSettingsStore
        self.releaseUpdater = releaseUpdater
        self.permissionClient = permissionClient

        let settings = (try? resolvedSettingsStore.load()) ?? .defaultValue
        selectedProfileID = SoundProfileCatalog.resolve(id: settings.selectedProfileID).id
        isEnabled = settings.isEnabled

        if let makeAudioEngine {
            engine = makeAudioEngine()
        } else {
            do {
                let player = try RealtimeAudioEngineKeySoundPlayer()
                self.player = player
                engine = KeySoundEngine(player: player)
                statusText = "Low-latency audio warm"
            } catch {
                do {
                    let player = try AVAudioEngineKeySoundPlayer()
                    self.player = player
                    engine = KeySoundEngine(player: player)
                    statusText = "Audio engine warm"
                } catch {
                    statusText = "Audio unavailable: \(error.localizedDescription)"
                }
            }
        }

        if isEnabled {
            startMonitoring()
        }
    }

    func refreshPermission(promptIfNeeded: Bool) {
        keyboardPermission = permissionClient.currentPermission(promptIfNeeded: promptIfNeeded)
    }

    func startMonitoring() {
        refreshPermission(promptIfNeeded: false)
        guard !needsKeyboardPermission else {
            statusText = "Permission is not visible to DDalGGak yet. Use Refresh permission or reset macOS privacy access."
            return
        }
        guard monitor == nil else {
            statusText = "Listening for keypresses"
            return
        }

        let monitor = GlobalKeyboardMonitor { [weak self] event in
            if Thread.isMainThread {
                MainActor.assumeIsolated {
                    self?.handle(event: event)
                }
            } else {
                Task { @MainActor in
                    self?.handle(event: event)
                }
            }
        }
        do {
            try monitor.start()
            self.monitor = monitor
            statusText = "Listening for keypresses"
        } catch {
            refreshPermission(promptIfNeeded: false)
            statusText = needsKeyboardPermission
                ? "Permission is not visible to DDalGGak yet. Reset macOS privacy access and reopen the app."
                : "Keyboard monitor unavailable: \(error.localizedDescription)"
        }
    }

    func stopMonitoring() {
        monitor?.stop()
        monitor = nil
        statusText = "Paused"
    }

    func updateToLatestRelease() {
        guard !isUpdating else {
            return
        }
        isUpdating = true
        statusText = "Downloading update"

        Task { @MainActor in
            do {
                try await releaseUpdater.downloadInstallAndRelaunch()
                statusText = "Relaunching update"
                NSApplication.shared.terminate(nil)
            } catch {
                isUpdating = false
                statusText = "Update failed: \(error.localizedDescription)"
            }
        }
    }

    private func normalizeSelectedProfileIfNeeded() {
        let resolvedID = SoundProfileCatalog.resolve(id: selectedProfileID).id
        guard resolvedID != selectedProfileID else {
            return
        }
        selectedProfileID = resolvedID
    }

    private func persistSettings() {
        guard !isRestoringSettings else {
            return
        }
        do {
            try settingsStore.save(DDalGGakSettings(selectedProfileID: selectedProfileID, isEnabled: isEnabled))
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
        guard let result = engine.handle(event: event, selectedProfileID: selectedProfileID) else {
            return
        }
        let now = ProcessInfo.processInfo.systemUptime
        guard now - lastFeedbackUpdateTime >= feedbackUpdateInterval else {
            return
        }
        lastFeedbackUpdateTime = now
        lastScheduleLatencyMilliseconds = result.scheduleLatencyMilliseconds
        statusText = "Played \(result.selectedProfileID) in \(String(format: "%.1f", result.scheduleLatencyMilliseconds)) ms"
    }
}
