// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "iso-9075-3",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "ISO 9075-3", targets: ["ISO 9075-3"]),
        .library(name: "ISO 9075-3 Test Support", targets: ["ISO 9075-3 Test Support"]),
    ],
    traits: [
        .trait(name: "Interface", description: "The call-level interface of ISO 9075 Part 3: connection, row and reader")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/iso-9075-2", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "ISO 9075-3",
            dependencies: [
                .product(name: "ISO 9075-2", package: "iso-9075-2", condition: .when(traits: ["Interface"])),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["Interface"])),
            ]
        ),
        .target(
            name: "ISO 9075-3 Test Support",
            dependencies: [.target(name: "ISO 9075-3")],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "ISO 9075-3 Tests",
            dependencies: [
                .target(name: "ISO 9075-3 Test Support"),
                .target(name: "ISO 9075-3"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions", condition: .when(traits: ["Interface"])),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
