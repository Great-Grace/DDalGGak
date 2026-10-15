import AppKit
import DDalGGakCore
import SwiftUI

struct ContentView: View {
    @ObservedObject var coordinator: DDalGGakCoordinator

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header
            Divider().overlay(DDalGGakPalette.divider)
            profileList
            volumeSlider
            variationSlider
            ControlBar(coordinator: coordinator, accent: selectedAccent)
            permissionStatus
            statusFooter
        }
        .padding(16)
        .frame(width: 340)
        .background(DDalGGakPalette.panel, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(DDalGGakPalette.stroke, lineWidth: 1)
        }
        .padding(8)
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 11) {
            Image(systemName: "keyboard.fill")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(selectedAccent)
                .frame(width: 24, height: 24)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 1) {
                Text("DDalGGak")
                    .font(.custom("Avenir Next Condensed", size: 26).weight(.heavy))
                    .foregroundStyle(DDalGGakPalette.primaryText)

                Text(coordinator.selectedProfile.displayName)
                    .font(.custom("Avenir Next", size: 11).weight(.semibold))
                    .foregroundStyle(DDalGGakPalette.secondaryText)
            }

            Spacer(minLength: 8)

            Toggle("Keyboard sounds", isOn: $coordinator.isEnabled)
                .labelsHidden()
                .toggleStyle(.switch)
                .tint(selectedAccent)
                .accessibilityLabel("Keyboard sounds")
        }
    }

    private var profileList: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text("Sound").ddSectionLabel()

            ForEach(SoundProfileCatalog.builtIn) { profile in
                SwitchRow(profile: profile, isSelected: profile.id == coordinator.selectedProfileID) {
                    coordinator.selectedProfileID = profile.id
                }
            }
        }
    }

    private var volumeSlider: some View {
        labeledSlider(
            title: "Volume",
            value: $coordinator.volume,
            step: nil,
            minLabel: Image(systemName: "speaker.fill"),
            maxLabel: Image(systemName: "speaker.wave.3.fill")
        )
    }

    private var variationSlider: some View {
        labeledSlider(
            title: "Variation",
            value: $coordinator.variationIntensity,
            step: 0.25,
            minLabel: Text("Uniform"),
            maxLabel: Text("Organic")
        )
        .help("Adds a slight random pitch and level change to every keystroke")
    }

    private func labeledSlider(
        title: String,
        value: Binding<Double>,
        step: Double?,
        minLabel: some View,
        maxLabel: some View
    ) -> some View {
        let percent = Int((value.wrappedValue * 100).rounded())
        return VStack(alignment: .leading, spacing: 7) {
            HStack {
                Text(title).ddSectionLabel()
                Spacer()
                Text("\(percent)%")
                    .font(.custom("Avenir Next", size: 11).weight(.bold))
                    .monospacedDigit()
                    .foregroundStyle(selectedAccent)
            }

            HStack(spacing: 8) {
                minLabel
                    .font(.custom("Avenir Next", size: 10))
                    .foregroundStyle(DDalGGakPalette.tertiaryText)

                Group {
                    if let step {
                        Slider(value: value, in: 0...1, step: step)
                    } else {
                        Slider(value: value, in: 0...1)
                    }
                }
                .tint(selectedAccent)
                .accessibilityLabel(title)
                .accessibilityValue("\(percent) percent")

                maxLabel
                    .font(.custom("Avenir Next", size: 10))
                    .foregroundStyle(DDalGGakPalette.tertiaryText)
            }
        }
    }

    private var permissionStatus: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: coordinator.needsKeyboardPermission ? "lock.trianglebadge.exclamationmark" : "checkmark.shield.fill")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(coordinator.needsKeyboardPermission ? DDalGGakPalette.warning : DDalGGakPalette.ok)
                .frame(width: 17)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 7) {
                Text(coordinator.needsKeyboardPermission
                    ? "Allow DDalGGak in Accessibility and Input Monitoring to hear key sounds. Typed text is never stored."
                    : coordinator.permissionMessage)
                    .font(.custom("Avenir Next", size: 11).weight(.medium))
                    .foregroundStyle(DDalGGakPalette.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)

                if coordinator.needsKeyboardPermission {
                    Button {
                        coordinator.retryPermission()
                    } label: {
                        Text("Check permission")
                            .font(.custom("Avenir Next", size: 11).weight(.heavy))
                            .foregroundStyle(selectedAccent)
                            .padding(.horizontal, 10)
                            .frame(height: 24)
                            .overlay {
                                RoundedRectangle(cornerRadius: 7, style: .continuous)
                                    .stroke(selectedAccent.opacity(0.55), lineWidth: 1)
                            }
                    }
                    .buttonStyle(.plain)
                    .help("Re-check Accessibility and Input Monitoring permissions")
                    .accessibilityHint("Checks Accessibility and Input Monitoring permissions again")
                }
            }
        }
        .padding(11)
        .background(DDalGGakPalette.recessed, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(DDalGGakPalette.hairline, lineWidth: 1)
        }
    }

    private var statusFooter: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(coordinator.isEnabled ? selectedAccent : DDalGGakPalette.disabled)
                .frame(width: 7, height: 7)
                .accessibilityHidden(true)

            Text(friendlyStatus)
                .font(.custom("Avenir Next", size: 11).weight(.semibold))
                .foregroundStyle(DDalGGakPalette.secondaryText)
                .lineLimit(2)

            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Status")
        .accessibilityValue(friendlyStatus)
    }

    private var selectedAccent: Color {
        DDalGGakPalette.accent(for: coordinator.selectedProfileID)
    }

    private var friendlyStatus: String {
        coordinator.statusText
    }
}
