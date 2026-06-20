// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "PlaneGame",
    platforms: [
        .macOS(.v13)
    ],
    targets: [
        .executableTarget(
            name: "PlaneGame",
            path: "Sources/PlaneGame",
            // Sound effects (and later, PNG art) live in Sources/PlaneGame/Resources
            // and are reached at runtime through Bundle.module.
            resources: [.process("Resources")]
        )
    ]
)
