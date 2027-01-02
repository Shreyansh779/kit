// swift-tools-version: 6.0
// Only for the tests. The app itself is built from project.yml.
import PackageDescription

let package = Package(
    name: "KitCore",
    platforms: [.macOS(.v15), .iOS(.v18)],
    products: [.library(name: "KitCore", targets: ["KitCore"])],
    targets: [
        .target(name: "KitCore", path: "Core"),
        .testTarget(name: "KitCoreTests", dependencies: ["KitCore"], path: "Tests", exclude: ["picks.txt", "Trial.plist", "Trial.shortcut"]),
    ]
)
