// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "MKSwitch",
    platforms: [.iOS(.v16)],
    products: [.library(name: "MKSwitch", targets: ["MKSwitch"])],
    dependencies: [],
    targets: [
        .target(name: "MKSwitch", dependencies: [])
    ]
)
