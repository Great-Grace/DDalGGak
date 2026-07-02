import DDalGGakCore
import DDalGGakMac
import SwiftUI

@main
struct DDalGGakApp: App {
    @StateObject private var coordinator = DDalGGakCoordinator()
    @StateObject private var updateController = UpdateController()

    init() {
        if let exitCode = SmokeCommand.runIfRequested() {
            Foundation.exit(Int32(exitCode))
        }
        if QAWindowCommand.runIfRequested() {
            Foundation.exit(0)
        }
    }

    var body: some Scene {
        MenuBarExtra {
            ContentView(coordinator: coordinator, updateController: updateController)
        } label: {
            Label("DDalGGak", systemImage: coordinator.isEnabled ? "keyboard.fill" : "keyboard")
        }
        .menuBarExtraStyle(.window)
    }
}
