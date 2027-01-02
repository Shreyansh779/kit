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
            let amounts = places.flatMap { place in
                lines[place].text.matches(of: /[0-9]+(?:[,.][0-9]+)*/).compactMap { match in
                    part(of: match.output, like: number).map { (place: place, range: match.range, text: $0) }
                }
            }
            if let amount = amounts.first {
                lines[amount.place].text.replaceSubrange(amount.range, with: "₹" + amount.text)
            } else if places.isEmpty, !number.isEmpty, number.allSatisfy(\.isASCII) {
                lines.append(line)
            } else {
                lines.append(ScreenLine(text: "₹?", box: line.box))
            }
        }
        return lines
    }

    /// The part of an English number that is the same as a Hindi one: all of it, or all but the misread sign in front.
    /// A Hindi digit stands for any digit, because the reader also sees them in ordinary ones.
    private static func part(of english: Substring, like hindi: String) -> Substring? {
        [english, english.dropFirst()].first { part in
            let (one, other) = (withoutCommas(part), withoutCommas(hindi))
            return part.first?.isNumber == true && one.count == other.count
                && zip(one, other).allSatisfy { $0 == $1 || $0.isNumber && ("०"..."९").contains($1) }
        }
    }

    /// The reader sometimes takes a comma for a dot, or misses it. It has three digits behind it, and a dot only one or two.
    private static func withoutCommas(_ number: some StringProtocol) -> String {
        String(number).replacing(/[,.]([0-9०-९]{3})(?![0-9०-९])/) { $0.1 }
    }
}
