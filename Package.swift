// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "ResourceMenubar",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "ResourceMenubar",
            path: "ResourceMenubar",
            exclude: ["Info.plist"],
            resources: [.process("Resources")],
            linkerSettings: [.linkedFramework("IOKit")]
        ),
        .testTarget(
            name: "ResourceMenubarTests",
            dependencies: ["ResourceMenubar"],
            path: "Tests"
        )
    ]
)
