import SwiftUI

/// The one main action on a screen.
struct BigButton: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.text(18, .bold))
            .foregroundStyle(.white)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(.ink.opacity(isEnabled ? 1 : 0.55), in: .rect(cornerRadius: 18))
            .pressed(configuration.isPressed)
    }
}

struct SmallButton: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.text(16, .bold))
            .foregroundStyle(.white)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .frame(minHeight: 44)
            .background(.ink.opacity(isEnabled ? 1 : 0.55), in: .rect(cornerRadius: 14))
            .pressed(configuration.isPressed)
    }
}

/// A white square with an icon. The title is still read out.
struct SquareButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .labelStyle(.iconOnly)
            .font(.system(size: 18, weight: .bold))
            .foregroundStyle(.ink)
            .frame(width: 44, height: 44)
            .background(.white, in: .rect(cornerRadius: 14))
            .pressed(configuration.isPressed)
    }
}

/// A smaller choice on a white card.
struct OrangeButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.text(16, .bold))
            .foregroundStyle(.ink)
            .padding(.horizontal, 16)
            .frame(minHeight: 44)
            .background(.ground, in: .rect(cornerRadius: 12))
            .pressed(configuration.isPressed)
    }
}

/// Bold words in a corner, such as "All days".
struct LinkButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.text(16, .bold))
            .underline()
            .frame(minWidth: 44, minHeight: 44, alignment: .trailing)
            .contentShape(.rect)
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

struct ChipButton: ButtonStyle {
    var isOn = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.text(16, .bold))
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .foregroundStyle(isOn ? .white : .ink)
            .padding(.horizontal, 8)
            .frame(maxWidth: .infinity, minHeight: 46)
            .background(isOn ? .ink : .peach, in: .rect(cornerRadius: 14))
            .pressed(configuration.isPressed)
            .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

/// Words only, for the way out.
struct QuietButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.text(16, .semibold))
            .foregroundStyle(.quietInk)
            .frame(maxWidth: .infinity, minHeight: 46)
            .contentShape(.rect)
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

extension ButtonStyle where Self == BigButton { static var big: BigButton { BigButton() } }
extension ButtonStyle where Self == SmallButton { static var small: SmallButton { SmallButton() } }
extension ButtonStyle where Self == SquareButton { static var square: SquareButton { SquareButton() } }
extension ButtonStyle where Self == OrangeButton { static var orange: OrangeButton { OrangeButton() } }
extension ButtonStyle where Self == LinkButton { static var link: LinkButton { LinkButton() } }
extension ButtonStyle where Self == QuietButton { static var quiet: QuietButton { QuietButton() } }
extension ButtonStyle where Self == ChipButton { static func chip(isOn: Bool = false) -> ChipButton { ChipButton(isOn: isOn) } }

private extension View {
    func pressed(_ isPressed: Bool) -> some View {
        scaleEffect(isPressed ? 0.96 : 1).animation(.easeOut(duration: 0.16), value: isPressed)
    }
}
