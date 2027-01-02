import CoreGraphics

/// A line of text on a screenshot, and where it is: in shares of the picture, counted from the bottom left.
struct ScreenLine: Equatable, Sendable {
    var text: String
    var box = CGRect(x: 0, y: 0, width: 1, height: 1)
    /// Only looked at for amounts.
    var isGreen = false
}

extension ScreenLine {
    /// The English reading gets names and digits right, but takes a rupee sign for a digit or a letter: "₹1,250" becomes "21,250".
    /// The Hindi reading knows the sign, but mixes up some digits. So an amount counts when the two fit together, and is "₹?" when they don't.
    static func merged(english: [ScreenLine], hindi: [ScreenLine]) -> [ScreenLine] {
        var lines = english
        for line in hindi where line.text.contains("₹") {
            let number = line.text.firstMatch(of: /₹\s*([0-9०-९]+(?:[,.][0-9०-९]+)*)/).map { String($0.1) } ?? ""
            let places = lines.indices.filter { lines[$0].box.intersects(line.box) }
            let numbers = places.flatMap { place in
                lines[place].text.matches(of: /[0-9]+(?:[,.][0-9]+)*/).map { (place: place, range: $0.range, text: String($0.output)) }
            }
            if let match = numbers.first(where: { fits($0.text, number) }) {
                lines[match.place].text.replaceSubrange(match.range, with: "₹" + match.text.suffix(number.count))
            } else if places.isEmpty, !number.isEmpty, number.allSatisfy(\.isASCII) {
                lines.append(line)
            } else {
                lines.append(ScreenLine(text: "₹?", box: line.box))
            }
        }
        return lines
    }

    /// Whether an English number is the same as a Hindi one, with at most the misread sign in front.
    /// A Hindi digit stands for any digit, because the reader also sees them in ordinary ones.
    private static func fits(_ english: String, _ hindi: String) -> Bool {
        !hindi.isEmpty && (0...1).contains(english.count - hindi.count)
            && zip(english.reversed(), hindi.reversed()).allSatisfy { $0 == $1 || $0.isNumber && ("०"..."९").contains($1) }
    }
}
