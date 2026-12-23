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
    dependencies: [
        .package(url: "https://github.com/BenjiLoyaApple/DesignKit", from: "0.4.2")
    ],
    targets: [
        .target(name: "RetailUI", dependencies: ["DesignKit"]),
        .testTarget(name: "RetailUITests", dependencies: ["RetailUI"])
    ]
)
