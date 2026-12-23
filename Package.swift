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
        .library(name: "ISO 9075-3", targets: ["ISO 9075-3"])
    ],
    traits: [
        .trait(name: "Interface", description: "The call-level interface of ISO 9075 Part 3: connection, row and reader")
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/iso-9075",
            branch: "main",
            traits: [.trait(name: "Interface", condition: .when(traits: ["Interface"]))]
        )
    ],
    targets: [
        .target(
            name: "ISO 9075-3",
            dependencies: [
                .product(name: "ISO 9075 Call-Level Interface", package: "iso-9075")
            ]
        ),
        .testTarget(
            name: "ISO 9075-3 Tests",
            dependencies: [
                .target(name: "ISO 9075-3")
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
