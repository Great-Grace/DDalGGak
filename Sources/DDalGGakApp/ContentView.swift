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
            title: String(localized: "Volume"),
            value: $coordinator.volume,
            step: nil,
            minLabel: Image(systemName: "speaker.fill"),
            maxLabel: Image(systemName: "speaker.wave.3.fill")
        )
    }

    private var variationSlider: some View {
        labeledSlider(
            title: String(localized: "Variation"),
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
                        Slider(value: value, in: 0...1, step: step, onEditingChanged: coordinator.setScrubbing)
                    } else {
                        Slider(value: value, in: 0...1, onEditingChanged: coordinator.setScrubbing)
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

    @ViewBuilder
    private var permissionStatus: some View {
        if coordinator.needsKeyboardPermission {
            permissionCard
        } else if coordinator.isMonitoring {
            HStack(spacing: 8) {
                Image(systemName: "checkmark.shield.fill")
                    .foregroundStyle(DDalGGakPalette.ok)
                    .accessibilityHidden(true)
                Text("Permissions OK. Typed text is never stored.")
                    .font(.custom("Avenir Next", size: 11).weight(.medium))
                    .foregroundStyle(DDalGGakPalette.secondaryText)
            }
        }
    }

    private var permissionCard: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 8) {
                Image(systemName: "lock.trianglebadge.exclamationmark")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(DDalGGakPalette.warning)
                    .accessibilityHidden(true)
                Text(permissionHeadline)
                    .font(.custom("Avenir Next", size: 12).weight(.bold))
                    .foregroundStyle(DDalGGakPalette.primaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }

            permissionRow(String(localized: "Input Monitoring"), detail: String(localized: "required"), granted: coordinator.permissionStatus.inputMonitoring)
            if coordinator.permissionStep == .needsAccessibility || coordinator.permissionStatus.accessibility {
                permissionRow(String(localized: "Accessibility"), detail: String(localized: "needed on this Mac"), granted: coordinator.permissionStatus.accessibility)
            }

            Text(permissionHint)
                .font(.custom("Avenir Next", size: 10.5).weight(.medium))
                .foregroundStyle(DDalGGakPalette.tertiaryText)
                .fixedSize(horizontal: false, vertical: true)

            if coordinator.permissionStep != .needsRelaunch {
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
                .help("Asks macOS again and opens the right Privacy & Security page")
                .accessibilityHint("Requests the missing permission and opens System Settings")
            }
        }
        .padding(11)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(DDalGGakPalette.recessed, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(DDalGGakPalette.hairline, lineWidth: 1)
        }
    }

    private func permissionRow(_ title: String, detail: String, granted: Bool) -> some View {
        HStack(spacing: 7) {
            Image(systemName: granted ? "checkmark.circle.fill" : "xmark.circle")
                .foregroundStyle(granted ? DDalGGakPalette.ok : DDalGGakPalette.warning)
                .accessibilityHidden(true)
            Text(title)
                .font(.custom("Avenir Next", size: 11).weight(.semibold))
                .foregroundStyle(DDalGGakPalette.primaryText)
            Text(detail)
                .font(.custom("Avenir Next", size: 10))
                .foregroundStyle(DDalGGakPalette.tertiaryText)
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(granted ? String(localized: "on") : String(localized: "off"))
    }

    private var permissionHeadline: String {
        switch coordinator.permissionStep {
        case .needsInputMonitoring:
            return String(localized: "Turn on Input Monitoring to hear key sounds")
        case .needsAccessibility:
            return String(localized: "One more: turn on Accessibility")
        case .needsRelaunch:
            return String(localized: "Quit and reopen DDalGGak")
        case .ready:
            return ""
        }
    }

    private var permissionHint: String {
        switch coordinator.permissionStep {
        case .needsInputMonitoring:
            return String(localized: "System Settings → Privacy & Security → Input Monitoring → turn on DDalGGak. Already on? Quit and reopen the app.")
        case .needsAccessibility:
            return String(localized: "This Mac also needs System Settings → Privacy & Security → Accessibility → DDalGGak. Sounds start automatically.")
        case .needsRelaunch:
            return String(localized: "macOS applies the new permission after the app restarts. Typed text is never stored.")
        case .ready:
            return ""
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
