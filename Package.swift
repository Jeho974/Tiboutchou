// swift-tools-version: 5.9
import PackageDescription
let package = Package(name: "Tiboutchou", targets: [
    .target(name: "Tiboutchou", path: "Core"),
    .testTarget(name: "Unit", dependencies: ["Tiboutchou"], path: "Tests")
])
