// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "InfographicKit",
    platforms: [
        .macOS(.v14),
        .iOS(.v17),
    ],
    products: [
        .library(
            name: "InfographicKit",
            targets: ["InfographicKit"]
        ),
        .executable(
            name: "LinkEducationDemo",
            targets: ["LinkEducationDemo"]
        ),
    ],
    targets: [
        .target(
            name: "InfographicKit",
            path: "Sources/InfographicKit"
        ),
        .executableTarget(
            name: "LinkEducationDemo",
            dependencies: ["InfographicKit"],
            path: "Examples/LinkEducationDemo"
        ),
        .testTarget(
            name: "InfographicKitTests",
            dependencies: ["InfographicKit"],
            path: "Tests/InfographicKitTests"
        ),
    ]
)
