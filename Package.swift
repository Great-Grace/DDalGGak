// swift-tools-version: 5.10

import PackageDescription

let package = Package(
    name: "DDalGGak",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "DDalGGakCore",
            targets: ["DDalGGakCore"]
        ),
        .library(
            name: "DDalGGakMac",
            targets: ["DDalGGakMac"]
        ),
        .executable(
            name: "DDalGGak",
            targets: ["DDalGGakApp"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/sparkle-project/Sparkle", from: "2.6.0"),
    ],
    targets: [
        .target(
            name: "DDalGGakCore"
        ),
        .target(
            name: "DDalGGakMac",
            dependencies: ["DDalGGakCore", .product(name: "Sparkle", package: "Sparkle")],
            resources: [
                .copy("Resources")
            ],
            linkerSettings: [
                .linkedFramework("ApplicationServices"),
                .linkedFramework("AVFoundation"),
                .linkedFramework("CoreGraphics")
            ]
        ),
        .executableTarget(
            name: "DDalGGakApp",
            dependencies: [
                "DDalGGakCore",
                "DDalGGakMac"
            ]
        ),
        .testTarget(
            name: "DDalGGakCoreTests",
            dependencies: ["DDalGGakCore"]
        ),
        .testTarget(
            name: "DDalGGakMacTests",
            dependencies: ["DDalGGakMac"]
        ),
        .testTarget(
            name: "DDalGGakAppTests",
            dependencies: ["DDalGGakApp"]
        )
    ]
)
