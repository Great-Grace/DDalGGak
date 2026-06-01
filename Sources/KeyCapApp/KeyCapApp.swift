import KeyCapCore
import SwiftUI

@main
struct KeyCapApp: App {
    @StateObject private var coordinator = KeyCapCoordinator()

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
            Label("KeyCap", systemImage: coordinator.isEnabled ? "keyboard.fill" : "keyboard")
        }
        .menuBarExtraStyle(.window)
    }
}
