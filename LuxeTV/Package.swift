// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "LuxeTV",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "LuxeTV", targets: ["LuxeTV"])
    ],
    dependencies: [
        // Dipendenze future se necessarie (es. Kingfisher per immagini, ecc.)
    ],
    targets: [
        .executableTarget(
            name: "LuxeTV",
            dependencies: [],
            path: "Sources/LuxeTV",
            resources: [
                .process("Resources")
            ]
        ),
        .testTarget(
            name: "LuxeTVTests",
            dependencies: ["LuxeTV"],
            path: "Tests"
        )
    ]
)
