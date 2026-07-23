// swift-tools-version: 6.3
import PackageDescription

let package = Package(
    name: "Generator",
    platforms: [.macOS(.v13)],
    dependencies: [
        .package(url: "https://github.com/luizmb/FP.git", from: "2.2.0"),
        .package(url: "https://github.com/luizmb/Hourglass.git", from: "1.0.1"),
    ],
    targets: [
        .target(
            name: "GeneratorCore",
            dependencies: [
                .product(name: "CoreFP", package: "FP"),
                .product(name: "CoreFPOperators", package: "FP"),
                .product(name: "DataStructure", package: "FP"),
                .product(name: "DataStructureOperators", package: "FP"),
                .product(name: "Hourglass", package: "Hourglass"),
            ]
        ),
        .executableTarget(name: "Generator", dependencies: ["GeneratorCore"]),
        .testTarget(
            name: "GeneratorCoreTests",
            dependencies: [
                "GeneratorCore",
                .product(name: "CoreFP", package: "FP"),
                .product(name: "CoreFPOperators", package: "FP"),
                .product(name: "DataStructure", package: "FP"),
                .product(name: "DataStructureOperators", package: "FP"),
            ]
        ),
    ]
)
