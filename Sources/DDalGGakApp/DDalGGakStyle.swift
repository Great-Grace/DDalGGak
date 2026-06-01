import SwiftUI

enum DDalGGakPalette {
    static let panel = Color(red: 0.020, green: 0.020, blue: 0.022)
    static let recessed = Color.white.opacity(0.055)
    static let row = Color.white.opacity(0.030)
    static let selectedRow = Color.white.opacity(0.078)
    static let stroke = Color.white.opacity(0.13)
    static let hairline = Color.white.opacity(0.075)
    static let divider = Color.white.opacity(0.08)
    static let primaryText = Color.white.opacity(0.94)
    static let secondaryText = Color.white.opacity(0.62)
    static let tertiaryText = Color.white.opacity(0.40)
    static let disabled = Color.white.opacity(0.24)
    static let warning = Color(red: 1.0, green: 0.70, blue: 0.34)
    static let ok = Color(red: 0.50, green: 0.92, blue: 0.62)
}

struct DDalGGakPrimaryButtonStyle: ButtonStyle {
    let accent: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.custom("Avenir Next", size: 12).weight(.heavy))
            .foregroundStyle(Color.black.opacity(0.88))
            .padding(.horizontal, 13)
            .frame(height: 32)
            .background(accent.opacity(configuration.isPressed ? 0.76 : 1.0), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.985 : 1.0)
            .animation(.snappy(duration: 0.14), value: configuration.isPressed)
    }
}

struct DDalGGakIconButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 12, weight: .bold))
            .foregroundStyle(Color.white.opacity(configuration.isPressed ? 0.58 : 0.78))
            .background(DDalGGakPalette.recessed.opacity(configuration.isPressed ? 1.3 : 1.0), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .stroke(DDalGGakPalette.hairline, lineWidth: 1)
            }
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.snappy(duration: 0.14), value: configuration.isPressed)
    }
}

struct DDalGGakSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.custom("Avenir Next", size: 11).weight(.bold))
            .foregroundStyle(Color.white.opacity(configuration.isPressed ? 0.58 : 0.76))
            .padding(.horizontal, 10)
            .frame(height: 30)
            .background(DDalGGakPalette.row.opacity(configuration.isPressed ? 1.8 : 1.0), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .stroke(DDalGGakPalette.hairline, lineWidth: 1)
            }
            .scaleEffect(configuration.isPressed ? 0.985 : 1.0)
            .animation(.snappy(duration: 0.14), value: configuration.isPressed)
    }
}
