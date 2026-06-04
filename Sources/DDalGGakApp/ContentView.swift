import AppKit
import DDalGGakCore
import SwiftUI

struct ContentView: View {
    @ObservedObject var coordinator: DDalGGakCoordinator

    @State private var licenseKeyInput: String = ""
    @State private var licenseMessage: String = ""
    @State private var showLicenseField: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header
            Divider().overlay(DDalGGakPalette.divider)
            profileList
            controlRow
            permissionStatus
            statusFooter
            licenseSection
            linkFooter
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
            Text("Sound")
                .font(.custom("Avenir Next", size: 10).weight(.heavy))
                .foregroundStyle(DDalGGakPalette.tertiaryText)
                .textCase(.uppercase)

            ForEach(SoundProfileCatalog.builtIn) { profile in
                profileButton(for: profile)
            }

            if !coordinator.customProfiles.isEmpty {
                Text("Custom Soundpacks")
                    .font(.custom("Avenir Next", size: 10).weight(.heavy))
                    .foregroundStyle(DDalGGakPalette.tertiaryText)
                    .textCase(.uppercase)
                    .padding(.top, 8)

                ForEach(coordinator.customProfiles) { profile in
                    profileButton(for: profile)
                }
            }

            Button {
                let url = SoundProfileCatalog.defaultCustomDirectoryURL()
                try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
                NSWorkspace.shared.open(url)
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "folder.badge.plus")
                    Text("Open Custom Soundpacks Folder")
                    Spacer()
                    Image(systemName: "arrow.up.forward.square")
                }
                .font(.custom("Avenir Next", size: 11).weight(.bold))
                .foregroundStyle(selectedAccent)
                .padding(.vertical, 6)
            }
            .buttonStyle(.plain)
            .padding(.top, 4)
        }
    }

    private var controlRow: some View {
        HStack(spacing: 8) {
            Button {
                coordinator.isEnabled = true
                coordinator.startMonitoring()
            } label: {
                Label("Listen", systemImage: "play.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(DDalGGakPrimaryButtonStyle(accent: selectedAccent))
            .keyboardShortcut(.defaultAction)
            .accessibilityHint("Starts global key monitoring for local keyboard sounds")

            Button {
                coordinator.stopMonitoring()
                coordinator.isEnabled = false
            } label: {
                Image(systemName: "pause.fill")
                    .frame(width: 36, height: 32)
            }
            .buttonStyle(DDalGGakIconButtonStyle())
            .accessibilityLabel("Pause")

            Button {
                NSApplication.shared.terminate(nil)
            } label: {
                Image(systemName: "power")
                    .frame(width: 36, height: 32)
            }
            .buttonStyle(DDalGGakIconButtonStyle())
            .accessibilityLabel("Quit DDalGGak")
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
                Text(coordinator.permissionMessage)
                    .font(.custom("Avenir Next", size: 11).weight(.medium))
                    .foregroundStyle(DDalGGakPalette.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)

                if coordinator.needsKeyboardPermission {
                    Button("Refresh permission") {
                        coordinator.refreshPermission(promptIfNeeded: true)
                    }
                    .buttonStyle(.plain)
                    .font(.custom("Avenir Next", size: 11).weight(.heavy))
                    .foregroundStyle(selectedAccent)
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

            Text(coordinator.statusText)
                .font(.custom("Avenir Next", size: 11).weight(.semibold))
                .foregroundStyle(DDalGGakPalette.secondaryText)
                .lineLimit(2)

            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Status")
        .accessibilityValue(coordinator.statusText)
    }

    private var licenseSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            if coordinator.licenseManager.tier == .pro {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Color(red: 0.56, green: 0.92, blue: 0.66))
                    Text("PRO — Lifetime License")
                        .font(.custom("Avenir Next", size: 11).weight(.heavy))
                        .foregroundStyle(DDalGGakPalette.primaryText)
                    Spacer()
                    Button("Deactivate") {
                        coordinator.licenseManager.deactivate()
                    }
                    .buttonStyle(.plain)
                    .font(.custom("Avenir Next", size: 10).weight(.bold))
                    .foregroundStyle(DDalGGakPalette.warning)
                }
            } else {
                if showLicenseField {
                    HStack(spacing: 6) {
                        TextField("XXXX-XXXX-XXXX-XXXX", text: $licenseKeyInput)
                            .textFieldStyle(.plain)
                            .font(.custom("Avenir Next", size: 11).weight(.medium))
                            .foregroundStyle(DDalGGakPalette.primaryText)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .background(DDalGGakPalette.recessed, in: RoundedRectangle(cornerRadius: 6))
                            .overlay(RoundedRectangle(cornerRadius: 6).stroke(DDalGGakPalette.hairline))

                        Button("OK") {
                            let success = coordinator.licenseManager.activate(key: licenseKeyInput)
                            if success {
                                licenseMessage = "Activated! Thank you."
                                showLicenseField = false
                                licenseKeyInput = ""
                            } else {
                                licenseMessage = "Invalid key format."
                            }
                        }
                        .buttonStyle(DDalGGakPrimaryButtonStyle(accent: selectedAccent))
                        .frame(width: 44)
                    }

                    if !licenseMessage.isEmpty {
                        Text(licenseMessage)
                            .font(.custom("Avenir Next", size: 10).weight(.medium))
                            .foregroundStyle(licenseMessage.contains("Thank") ? DDalGGakPalette.ok : DDalGGakPalette.warning)
                    }
                } else {
                    HStack(spacing: 8) {
                        Button {
                            NSWorkspace.shared.open(DDalGGakLinks.purchase)
                        } label: {
                            Label("Get License — $1", systemImage: "cart.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(DDalGGakPrimaryButtonStyle(accent: Color(red: 0.56, green: 0.92, blue: 0.66)))

                        Button {
                            showLicenseField = true
                        } label: {
                            Label("Activate", systemImage: "key.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(DDalGGakSecondaryButtonStyle())
                    }
                }
            }
        }
    }

    private var linkFooter: some View {
        HStack(spacing: 8) {
            Button {
                coordinator.updateToLatestRelease()
            } label: {
                Label(coordinator.isUpdating ? "Updating" : "Update", systemImage: "arrow.down.circle.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(DDalGGakSecondaryButtonStyle())
            .disabled(coordinator.isUpdating)
            .accessibilityHint("Downloads the latest DDalGGak GitHub Release and relaunches the app")

            Button {
                NSWorkspace.shared.open(DDalGGakLinks.donation)
            } label: {
                Label("Coffee", systemImage: "heart.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(DDalGGakSecondaryButtonStyle())
            .accessibilityHint("Opens the DDalGGak support page")
        }
    }

    private var selectedAccent: Color {
        accentColor(for: coordinator.selectedProfileID)
    }

    private func profileButton(for profile: SoundProfile) -> some View {
        let isSelected = profile.id == coordinator.selectedProfileID
        let accent = accentColor(for: profile.id)

        return Button {
            coordinator.selectedProfileID = profile.id
        } label: {
            HStack(spacing: 10) {
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(accent)
                    .frame(width: 7, height: 28)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 1) {
                    Text(profile.displayName)
                        .font(.custom("Avenir Next", size: 13).weight(.bold))
                        .foregroundStyle(DDalGGakPalette.primaryText)

                    Text(profile.summary)
                        .font(.custom("Avenir Next", size: 10).weight(.medium))
                        .foregroundStyle(DDalGGakPalette.tertiaryText)
                        .lineLimit(1)
                }

                Spacer(minLength: 8)

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(isSelected ? accent : DDalGGakPalette.disabled)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 8)
            .background(isSelected ? DDalGGakPalette.selectedRow : DDalGGakPalette.row, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .stroke(isSelected ? accent.opacity(0.62) : DDalGGakPalette.hairline, lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Select \(profile.displayName)")
        .accessibilityValue(isSelected ? "Selected" : "Not selected")
    }

    private func accentColor(for profileID: String) -> Color {
        switch profileID {
        case "blue":
            Color(red: 0.30, green: 0.68, blue: 1.0)
        case "brown":
            Color(red: 0.84, green: 0.54, blue: 0.30)
        case "red":
            Color(red: 1.0, green: 0.33, blue: 0.37)
        case "thock":
            Color(red: 0.56, green: 0.92, blue: 0.66)
        default:
            Color(red: 0.84, green: 0.88, blue: 0.92)
        }
    }
}
