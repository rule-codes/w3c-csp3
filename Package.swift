// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "w3c-csp3",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "W3C CSP3", targets: ["W3C CSP3"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/w3c", branch: "main"),
        .package(url: "https://github.com/rule-codes/nist-fips-180-4", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-791", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4648", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
    ],
    targets: [
        .target(
            name: "W3C CSP3",
            dependencies: [
                .product(name: "W3C", package: "w3c"),
                .product(name: "FIPS 180-4", package: "nist-fips-180-4"),
                .product(name: "IETF RFC 791", package: "ietf-rfc-791"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648"),
                .product(name: "Byte", package: "byte"),
            ]
        ),
        .testTarget(
            name: "W3C CSP3 Tests",
            dependencies: [
                .target(name: "W3C CSP3"),
                .product(name: "Byte", package: "byte"),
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
