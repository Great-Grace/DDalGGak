import AppKit
import SwiftUI

struct ControlBar: View {
    @ObservedObject var coordinator: DDalGGakCoordinator
    let accent: Color

    var body: some View {
        HStack(spacing: 8) {
            Button {
                coordinator.isEnabled.toggle()
            } label: {
                Label(
                    coordinator.isEnabled ? "Pause" : "Listen",
                    systemImage: coordinator.isEnabled ? "pause.fill" : "play.fill"
                )
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(DDalGGakPrimaryButtonStyle(accent: accent))
            .keyboardShortcut(.defaultAction)
            .help(coordinator.isEnabled ? "Pause key sounds" : "Start listening and play key sounds")
            .accessibilityHint(coordinator.isEnabled
                ? "Stops global key monitoring"
                : "Starts global key monitoring for local keyboard sounds")

            Rectangle()
                .fill(DDalGGakPalette.divider)
                .frame(width: 1, height: 20)
                .accessibilityHidden(true)

            Button {
                NSApplication.shared.terminate(nil)
            } label: {
                Image(systemName: "power")
                    .frame(width: 34, height: 32)
            }
            .buttonStyle(DDalGGakIconButtonStyle(
                tint: DDalGGakPalette.danger,
                stroke: DDalGGakPalette.danger.opacity(0.4)
            ))
            .help("Quit DDalGGak")
            .accessibilityLabel("Quit DDalGGak")
        }
    }
}
