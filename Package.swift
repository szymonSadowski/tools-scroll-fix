// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ScrollFix",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "ScrollFix",
            path: "Sources/ScrollFix",
            linkerSettings: [
                .linkedFramework("CoreGraphics"),
                .linkedFramework("ApplicationServices"),
            ]
        )
    ]
)
