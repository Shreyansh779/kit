import Foundation

/// Something to save for, built as a kit of ten parts that each cost a tenth of the price.
struct Goal: Codable, Identifiable, Equatable, Sendable {
    var id = UUID()
    var name: String
    /// Which drawing it uses, as an id in kits.json.
    var kit: String
    var price: Int
}
