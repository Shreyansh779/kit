/// What a payment was for.
enum Purpose: String, Codable, CaseIterable, Sendable {
    case food, travel, shopping, fun, bills, other

    var name: String { rawValue.capitalized }

    /// A first guess from the shop's name. Nil when nothing in it is familiar.
    static func guess(_ shop: String) -> Purpose? {
        let words = Set(shop.lowercased().split { !$0.isLetter }.map(String.init))
        return familiar.first { !$0.words.isDisjoint(with: words) }?.purpose
    }

    // The order matters: "Medical Store" is not shopping, "Metro Canteen" is a guess either way.
    private static let familiar: [(purpose: Purpose, words: Set<String>)] = [
        (.other, ["medical", "medicals", "medicos", "pharmacy", "chemist", "chemists", "hospital", "clinic", "apollo", "pharmeasy", "diagnostics"]),
        (.food, ["swiggy", "zomato", "canteen", "cafe", "coffee", "tea", "chai", "restaurant", "dhaba", "kitchen", "bakery", "bakers", "sweets", "juice", "juices", "pizza", "burger", "biryani", "food", "foods", "mess", "tiffin", "tiffins", "dominos", "mcdonalds", "kfc", "starbucks", "snacks", "momos", "dosa", "eatery", "blinkit", "zepto", "instamart", "bigbasket", "kirana", "grocery", "groceries", "supermarket", "provision", "provisions", "vegetables", "fruits", "dairy", "milk"]),
        (.travel, ["uber", "ola", "rapido", "metro", "dmrc", "irctc", "redbus", "auto", "cab", "cabs", "taxi", "petrol", "petroleum", "fuel", "fuels", "filling", "parking", "fastag", "toll", "yatri", "indigo", "makemytrip", "goibibo", "ixigo", "railway", "railways", "bus", "travels", "transport", "airlines", "bmtc", "ksrtc", "msrtc"]),
        (.bills, ["jio", "airtel", "vodafone", "bsnl", "recharge", "electricity", "bescom", "bses", "power", "gas", "broadband", "fibernet", "rent", "hostel", "insurance", "lic", "emi", "school", "college", "university", "society", "dth"]),
        (.fun, ["bookmyshow", "pvr", "inox", "cinema", "cinemas", "cinepolis", "movies", "netflix", "spotify", "hotstar", "jiohotstar", "steam", "playstation", "games", "gaming", "turf", "bowling"]),
        (.shopping, ["amazon", "flipkart", "myntra", "ajio", "meesho", "nykaa", "decathlon", "croma", "dmart", "reliance", "stationers", "stationery", "books", "mall", "garments", "fashion", "tailor", "tailors", "electronics", "footwear", "textiles", "boutique", "store", "stores", "mart"]),
    ]
}
