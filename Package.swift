// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "RetailUI",
    platforms: [
        .iOS(.v26),
        .macOS(.v26)
    ],
    products: [
        .library(name: "RetailUI", targets: ["RetailUI"])
    ],
    targets: [
        .target(name: "RetailUI"),
        .testTarget(name: "RetailUITests", dependencies: ["RetailUI"])
    ]
)
