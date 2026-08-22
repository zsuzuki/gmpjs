// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "JSONSender",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "JSONSender", targets: ["JSONSender"])
    ],
    targets: [
        .executableTarget(
            name: "JSONSender",
            path: "Sources/JSONSender"
        ),
        .testTarget(
            name: "JSONSenderTests",
            dependencies: ["JSONSender"],
            path: "Tests/JSONSenderTests"
        )
    ]
)
