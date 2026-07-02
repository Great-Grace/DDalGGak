import AppKit
import DDalGGakMac
import SwiftUI

@MainActor
enum QAWindowCommand {
    static func runIfRequested(arguments: [String] = CommandLine.arguments) -> Bool {
        guard arguments.contains("--qa-window") else {
            return false
        }

        let secondsText = value(after: "--qa-window-seconds", in: arguments) ?? "20"
        let seconds = Double(secondsText) ?? 20
        let renderPath = value(after: "--qa-render-path", in: arguments)
        let app = NSApplication.shared
        app.setActivationPolicy(.regular)

        let coordinator = DDalGGakCoordinator()
        let updateController = UpdateController()
        let showTuner = Binding.constant(false)
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 372, height: 500),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.center()
        window.title = "DDalGGak"
        window.contentView = NSHostingView(
            rootView: ZStack {
                Color(red: 0.020, green: 0.020, blue: 0.022)
                    .ignoresSafeArea()
                ContentView(coordinator: coordinator, updateController: updateController, showTuner: showTuner)
            }
            .preferredColorScheme(.dark)
        )
        window.makeKeyAndOrderFront(nil)
        app.activate(ignoringOtherApps: true)

        if let renderPath {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                render(window: window, to: URL(fileURLWithPath: renderPath))
                app.terminate(nil)
            }
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + seconds) {
                app.terminate(nil)
            }
        }
        app.run()
        return true
    }

    private static func render(window: NSWindow, to fileURL: URL) {
        guard let view = window.contentView else {
            return
        }

        view.layoutSubtreeIfNeeded()
        guard let representation = view.bitmapImageRepForCachingDisplay(in: view.bounds) else {
            return
        }
        view.cacheDisplay(in: view.bounds, to: representation)
        guard let data = representation.representation(using: .png, properties: [:]) else {
            return
        }
        do {
            try data.write(to: fileURL, options: .atomic)
        } catch {
            fputs("failed to write QA render: \(error)\n", stderr)
        }
    }

    private static func value(after flag: String, in arguments: [String]) -> String? {
        guard let index = arguments.firstIndex(of: flag) else {
            return nil
        }
        let valueIndex = arguments.index(after: index)
        guard valueIndex < arguments.endIndex else {
            return nil
        }
        return arguments[valueIndex]
    }
}
