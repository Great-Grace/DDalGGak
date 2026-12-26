import DDalGGakCore
import SwiftUI

struct SwitchRow: View {
    let profile: SoundProfile
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        let accent = DDalGGakPalette.accent(for: profile.id)

        Button(action: action) {
            HStack(spacing: 10) {
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(accent)
                    .frame(width: 6)
                    .padding(.vertical, 1)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 2) {
                    Text(profile.displayName)
                        .font(.custom("Avenir Next", size: 13).weight(.bold))
                        .foregroundStyle(DDalGGakPalette.primaryText)

                    Text(LocalizedStringKey(profile.summary))
                        .font(.custom("Avenir Next", size: 10).weight(.medium))
                        .foregroundStyle(DDalGGakPalette.secondaryText)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 6)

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
            .contentShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Select \(profile.displayName)")
        .accessibilityValue(isSelected ? String(localized: "Selected") : String(localized: "Not selected"))
    }
}
