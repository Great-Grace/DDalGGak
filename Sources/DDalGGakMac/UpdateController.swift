import Foundation
import Sparkle

public final class UpdateController: ObservableObject {
    /// Sparkle auto-update is disabled for the unsigned first release: the updater is never started,
    /// so the app makes no network requests and the "Check for Updates" button is hidden.
    /// Set to `true` (and restore SUFeedURL/SUPublicEDKey in Info.plist) to re-enable.
    public static let isEnabled = false

    private let updaterController: SPUStandardUpdaterController

    public init() {
        updaterController = SPUStandardUpdaterController(
            startingUpdater: Self.isEnabled,
            updaterDelegate: nil,
            userDriverDelegate: nil
        )
    }

    public var canCheckForUpdates: Bool {
        Self.isEnabled && updaterController.updater.canCheckForUpdates
    }

    public func checkForUpdates() {
        guard Self.isEnabled else { return }
        updaterController.checkForUpdates(nil)
    }

    public var automaticallyChecksForUpdates: Bool {
        get { updaterController.updater.automaticallyChecksForUpdates }
        set { updaterController.updater.automaticallyChecksForUpdates = newValue }
    }
}
