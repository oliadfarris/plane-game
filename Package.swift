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
            path: "Sources/PlaneGame"
            // When the first PNG lands in ../../Resources, move art into
            // Sources/PlaneGame/Resources and add:
            //   resources: [.process("Resources")]
        )
    ]
)
