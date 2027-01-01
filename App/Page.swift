enum Page: String, CaseIterable, Identifiable {
    case home, spending, kits

    var id: Self { self }
    var title: String { rawValue.capitalized }
}
