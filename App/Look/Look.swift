import SwiftUI

/// The colours of the kit: everything is moulded orange plastic, white card or dark ink.
extension ShapeStyle where Self == Color {
    static var ground: Color { Color(hex: 0xFF7A2F) }
    static var ink: Color { Color(hex: 0x221006) }
    static var plastic: Color { Color(hex: 0xC4480A) }
    static var edge: Color { Color(hex: 0xFFB183) }
    static var peach: Color { Color(hex: 0xFFE3D2) }
    static var shade: Color { Color(hex: 0xFFD3B8) }
    /// Quieter text on orange.
    static var softInk: Color { Color(hex: 0x4A2410) }
    /// Quieter text on white.
    static var quietInk: Color { Color(hex: 0x6B4230) }
}

private extension Color {
    init(hex: UInt32) {
        self.init(.sRGB, red: Double(hex >> 16) / 255, green: Double(hex >> 8 & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }
}

/// The weights of Figtree that Tools/fonts.py makes.
enum Figtree: String {
    case medium = "Figtree-Medium", semibold = "Figtree-SemiBold", bold = "Figtree-Bold", heavy = "Figtree-ExtraBold"
}

extension Font {
    /// Unbounded, for headings and big amounts.
    static func display(_ size: Double) -> Font { .custom("Unbounded-Kit", size: size, relativeTo: .title) }

    /// Figtree, for everything else.
    static func text(_ size: Double, _ weight: Figtree = .medium) -> Font { .custom(weight.rawValue, size: size, relativeTo: .body) }
}
