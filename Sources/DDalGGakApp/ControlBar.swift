import AppKit
import DDalGGakMac
import SwiftUI

struct ControlBar: View {
    @ObservedObject var coordinator: DDalGGakCoordinator
    @ObservedObject var updateController: UpdateController
    @Binding var showTuner: Bool
    let accent: Color

    var body: some View {
        HStack(spacing: 8) {
            Button {
                coordinator.isEnabled = true
                coordinator.startMonitoring()
            } label: {
                Label("Listen", systemImage: "play.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(DDalGGakPrimaryButtonStyle(accent: accent))
            .keyboardShortcut(.defaultAction)
            .help("Start listening and play key sounds")
            .accessibilityHint("Starts global key monitoring for local keyboard sounds")

            iconButton("pause.fill", label: "Pause", help: "Pause key sounds") {
                coordinator.stopMonitoring()
                coordinator.isEnabled = false
            }

            iconButton("slider.horizontal.3", label: "Sound Tuner", help: "Open Sound Tuner") {
                showTuner = true
                if let url = URL(string: "ddalggak://sound-tuner") {
                    NSWorkspace.shared.open(url)
                }
            }

            if UpdateController.isEnabled {
                iconButton("arrow.triangle.2.circlepath", label: "Check for Updates", help: "Check for updates") {
                    updateController.checkForUpdates()
                }
                .disabled(!updateController.canCheckForUpdates)
            }

            Rectangle()
                .fill(DDalGGakPalette.divider)
                .frame(width: 1, height: 20)
                .accessibilityHidden(true)

            iconButton("power", label: "Quit DDalGGak", help: "Quit DDalGGak", destructive: true) {
                NSApplication.shared.terminate(nil)
            }
        }
    }

    private func iconButton(_ symbol: String, label: String, help: String, destructive: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .frame(width: 34, height: 32)
        }
        .buttonStyle(DDalGGakIconButtonStyle(
            tint: destructive ? DDalGGakPalette.danger : Color.white.opacity(0.78),
            stroke: destructive ? DDalGGakPalette.danger.opacity(0.4) : DDalGGakPalette.hairline
        ))
        .help(help)
        .accessibilityLabel(label)
    }
}
