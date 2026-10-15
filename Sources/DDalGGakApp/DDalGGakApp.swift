import AppKit
import DDalGGakCore
import SwiftUI

@MainActor
final class DDalGGakAppDelegate: NSObject, NSApplicationDelegate {
    // Lazy so `--smoke` and `--qa-window` exit before the audio engine starts.
    lazy var coordinator = DDalGGakCoordinator()

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Menu bar content is only built when the menu opens, so start listening here.
        coordinator.launch()
    }
}

@main
struct DDalGGakApp: App {
    @NSApplicationDelegateAdaptor(DDalGGakAppDelegate.self) private var appDelegate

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
            ContentView(coordinator: appDelegate.coordinator)
        } label: {
            MenuBarIcon(coordinator: appDelegate.coordinator)
        }
        .menuBarExtraStyle(.window)
    }
}

private struct MenuBarIcon: View {
    @ObservedObject var coordinator: DDalGGakCoordinator

    var body: some View {
        Label("DDalGGak", systemImage: coordinator.isEnabled ? "keyboard.fill" : "keyboard")
    }
}
