import Foundation

/// A drawn thing in ten parts. Tools/bake.mjs works out where everything goes, so the app only has to draw it.
/// Positions are in a 342 by 292 frame.
struct Kit: Decodable, Identifiable, Sendable {
    /// Moves a drawing into the frame.
    struct Place: Decodable, Equatable, Sendable {
        let at: CGPoint
        let scale: Double
    }

    enum Tone: String, Decodable, Sendable { case white = "w", ink = "k", shade = "s" }

    struct Shape: Decodable, Sendable {
        let tone: Tone
        /// Absolute M, L, C, Q and Z commands only.
        let d: String
        /// Set for a tube or a strap, which is a line this thick.
        let line: Double?
    }

    struct Part: Decodable, Sendable {
        let name: String
        let box: CGRect
        /// Where it hangs while it isn't paid for.
        let slot: Place
        /// The bits of plastic that hold it: one stays on the frame, one goes when the part comes off.
        let stub: [CGPoint]
        let runner: [CGPoint]
        /// Higher is in front.
        let depth: Int
        /// The part itself, then the details on it.
        let shapes: [Shape]
    }

    let id: String
    let name: String
    let box: CGRect
    /// Where the finished parts stand while others are still loose, and once all ten are on.
    let home: Place
    let done: Place
    /// In the order they get paid for.
    let parts: [Part]
}
