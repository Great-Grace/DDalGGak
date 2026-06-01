// swift-tools-version: 6.3

import PackageDescription

let package = Package(
    name: "KeyCap",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "KeyCapCore",
            targets: ["KeyCapCore"]
        ),
        .library(
            name: "KeyCapMac",
            targets: ["KeyCapMac"]
        ),
        .executable(
            name: "KeyCap",
            targets: ["KeyCapApp"]
        )
    ],
    targets: [
        .target(
            name: "KeyCapCore"
        ),
        .target(
            name: "KeyCapMac",
            dependencies: ["KeyCapCore"],
            linkerSettings: [
                .linkedFramework("ApplicationServices"),
                .linkedFramework("AVFoundation"),
                .linkedFramework("CoreGraphics")
            ]
        ),
        .executableTarget(
            name: "KeyCapApp",
            dependencies: [
                "KeyCapCore",
                "KeyCapMac"
            ]
        ),
        .testTarget(
            name: "KeyCapCoreTests",
            dependencies: ["KeyCapCore"]
        ),
        .testTarget(
            name: "KeyCapMacTests",
            dependencies: ["KeyCapMac"]
        ),
        .testTarget(
            name: "KeyCapAppTests",
            dependencies: ["KeyCapApp"]
        )
    ]
)
