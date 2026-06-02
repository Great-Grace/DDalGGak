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
    targets: [
        .target(
            name: "DDalGGakCore"
        ),
        .target(
            name: "DDalGGakRealtime"
        ),
        .target(
            name: "DDalGGakMac",
            dependencies: [
                "DDalGGakCore",
                "DDalGGakRealtime"
            ],
            resources: [
                .process("Resources")
            ],
            linkerSettings: [
                .linkedFramework("ApplicationServices"),
                .linkedFramework("AudioToolbox"),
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
            dependencies: [
                "DDalGGakMac",
                "DDalGGakRealtime"
            ]
        ),
        .testTarget(
            name: "DDalGGakAppTests",
            dependencies: ["DDalGGakApp"]
        )
    ]
)
