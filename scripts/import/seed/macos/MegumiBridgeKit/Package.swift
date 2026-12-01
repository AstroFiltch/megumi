// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "MegumiBridgeKit",
    platforms: [
        .macOS(.v13),
    ],
    products: [
        .library(name: "MegumiBridgeKit", targets: ["MegumiBridgeKit"]),
    ],
    targets: [
        .target(name: "MegumiBridgeKit"),
        .testTarget(name: "MegumiBridgeKitTests", dependencies: ["MegumiBridgeKit"]),
    ]
)
