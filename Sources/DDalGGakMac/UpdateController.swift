import Foundation
import Sparkle

public final class UpdateController: ObservableObject {
    private let updaterController: SPUStandardUpdaterController

    public init() {
        updaterController = SPUStandardUpdaterController(
            startingUpdater: true,
            updaterDelegate: nil,
            userDriverDelegate: nil
        )
    }

    public var canCheckForUpdates: Bool {
        updaterController.updater.canCheckForUpdates
    }

    public func checkForUpdates() {
        updaterController.checkForUpdates(nil)
    }

    public var automaticallyChecksForUpdates: Bool {
        get { updaterController.updater.automaticallyChecksForUpdates }
        set { updaterController.updater.automaticallyChecksForUpdates = newValue }
    }
}
