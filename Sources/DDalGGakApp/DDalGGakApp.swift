import DDalGGakCore
import SwiftUI

@main
struct DDalGGakApp: App {
    @StateObject private var coordinator = DDalGGakCoordinator()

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
            ContentView(coordinator: coordinator)
        } label: {
            Label("DDalGGak", systemImage: coordinator.isEnabled ? "keyboard.fill" : "keyboard")
        }
        .menuBarExtraStyle(.window)
    }
}
