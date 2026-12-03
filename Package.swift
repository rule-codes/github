// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "github",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "GitHub",
            targets: ["GitHub"]
        ),
        .library(
            name: "GitHub App",
            targets: ["GitHub App"]
        ),
        .library(
            name: "GitHub OAuth",
            targets: ["GitHub OAuth"]
        ),
        .library(
            name: "GitHub Organizations",
            targets: ["GitHub Organizations"]
        ),
        .library(
            name: "GitHub HTTP Client",
            targets: ["GitHub HTTP Client"]
        ),
        .library(
            name: "GitHub Repositories",
            targets: ["GitHub Repositories"]
        ),
        .library(
            name: "GitHub Stargazers",
            targets: ["GitHub Stargazers"]
        ),
        .library(
            name: "GitHub Traffic",
            targets: ["GitHub Traffic"]
        ),
        .library(
            name: "GitHub Users",
            targets: ["GitHub Users"]
        ),
        .library(
            name: "GitHub Workflows",
            targets: ["GitHub Workflows"]
        ),
    ],
    traits: [
        .trait(name: "HTTPClient", description: "GitHub clients that send their requests over swift-http-client")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/keychain", branch: "main"),
        .package(url: "https://github.com/rule-codes/http-client", branch: "main"),
        .package(url: "https://github.com/rule-codes/http-router", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3339", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-8288", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9110", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/async",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/either",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/ietf-rfc-3986",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/github-standard",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/byte",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/environment",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/file-system",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/kernel",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/json",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/process",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/signature",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/tagged",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/ietf-rfc-4648",
            branch: "main"
        ),
    ],
    targets: [
        .target(
            name: "GitHub",
            dependencies: [
                .target(name: "GitHub App"),
                .target(name: "GitHub OAuth"),
                .target(name: "GitHub Organizations"),
                .target(name: "GitHub Repositories"),
                .target(name: "GitHub Stargazers"),
                .target(name: "GitHub Traffic"),
                .target(name: "GitHub Users"),
                .target(name: "GitHub Workflows"),
            ]
        ),
        .target(
            name: "GitHub App",
            dependencies: [
                .product(name: "Keychain Security", package: "keychain"),
                .product(
                    name: "Byte",
                    package: "byte"
                ),
                .product(
                    name: "Either",
                    package: "either"
                ),
                .product(
                    name: "Environment",
                    package: "environment"
                ),
                .product(
                    name: "File System",
                    package: "file-system"
                ),
                .product(
                    name: "GitHub Standard",
                    package: "github-standard"
                ),
                .product(
                    name: "Kernel Core",
                    package: "kernel"
                ),
                .product(
                    name: "JSON",
                    package: "json"
                ),
                .product(
                    name: "Process",
                    package: "process"
                ),
                .product(
                    name: "RFC 4648",
                    package: "ietf-rfc-4648"
                ),
                .product(
                    name: "Signature",
                    package: "signature"
                ),
            ]
        ),
        .testTarget(
            name: "GitHub App Core Tests",
            dependencies: [.target(name: "GitHub App")]
        ),
        .target(
            name: "GitHub OAuth",
            dependencies: [
                .product(
                    name: "GitHub Standard",
                    package: "github-standard"
                )
            ]
        ),
        .testTarget(
            name: "GitHub OAuth Core Tests",
            dependencies: [
                .target(name: "GitHub OAuth"),
                .product(name: "RFC 3986", package: "ietf-rfc-3986"),
            ]
        ),
        .target(
            name: "GitHub Organizations",
            dependencies: [
                .product(
                    name: "Async Lifecycle",
                    package: "async"
                ),
                .product(
                    name: "Either",
                    package: "either"
                ),
                .product(
                    name: "GitHub Standard",
                    package: "github-standard"
                ),
            ]
        ),
        .testTarget(
            name: "GitHub Organizations Core Tests",
            dependencies: [
                .target(name: "GitHub Organizations"),
                .product(
                    name: "Tagged",
                    package: "tagged"
                ),
            ]
        ),
        .target(
            name: "GitHub HTTP Client",
            dependencies: [
                .target(name: "GitHub Organizations"),
                .target(name: "GitHub Users"),
                .target(name: "GitHub Workflows"),
                .product(name: "HTTP Client", package: "http-client", condition: .when(traits: ["HTTPClient"])),
                .product(name: "HTTP", package: "http-router", condition: .when(traits: ["HTTPClient"])),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["HTTPClient"])),
                .product(name: "JSON", package: "json", condition: .when(traits: ["HTTPClient"])),
                .product(name: "RFC 3339", package: "ietf-rfc-3339", condition: .when(traits: ["HTTPClient"])),
                .product(name: "RFC 3986", package: "ietf-rfc-3986", condition: .when(traits: ["HTTPClient"])),
                .product(name: "RFC 8288", package: "ietf-rfc-8288", condition: .when(traits: ["HTTPClient"])),
                .product(name: "RFC 9110", package: "ietf-rfc-9110", condition: .when(traits: ["HTTPClient"])),
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["HTTPClient"])),
            ]
        ),
        .testTarget(
            name: "GitHub HTTP Client Tests",
            dependencies: [
                .target(name: "GitHub HTTP Client"),
                .product(name: "HTTP Client", package: "http-client", condition: .when(traits: ["HTTPClient"])),
                .product(name: "HTTP", package: "http-router", condition: .when(traits: ["HTTPClient"])),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["HTTPClient"])),
                .product(name: "JSON", package: "json", condition: .when(traits: ["HTTPClient"])),
                .product(name: "RFC 3339", package: "ietf-rfc-3339", condition: .when(traits: ["HTTPClient"])),
                .product(name: "RFC 9110", package: "ietf-rfc-9110", condition: .when(traits: ["HTTPClient"])),
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["HTTPClient"])),
            ]
        ),
        .target(
            name: "GitHub Repositories",
            dependencies: [
                .product(
                    name: "GitHub Standard",
                    package: "github-standard"
                )
            ]
        ),
        .testTarget(
            name: "GitHub Repositories Core Tests",
            dependencies: [
                .target(name: "GitHub Repositories"),
                .product(
                    name: "Tagged",
                    package: "tagged"
                ),
            ]
        ),
        .target(
            name: "GitHub Stargazers",
            dependencies: [
                .product(
                    name: "Async Lifecycle",
                    package: "async"
                ),
                .product(
                    name: "Either",
                    package: "either"
                ),
                .product(
                    name: "GitHub Standard",
                    package: "github-standard"
                ),
            ]
        ),
        .testTarget(
            name: "GitHub Stargazers Core Tests",
            dependencies: [
                .target(name: "GitHub Stargazers"),
                .product(
                    name: "Tagged",
                    package: "tagged"
                ),
            ]
        ),
        .target(
            name: "GitHub Traffic",
            dependencies: [
                .product(
                    name: "GitHub Standard",
                    package: "github-standard"
                )
            ]
        ),
        .testTarget(
            name: "GitHub Traffic Core Tests",
            dependencies: [
                .target(name: "GitHub Traffic"),
                .product(
                    name: "Tagged",
                    package: "tagged"
                ),
            ]
        ),
        .target(
            name: "GitHub Users",
            dependencies: [
                .product(
                    name: "Async Lifecycle",
                    package: "async"
                ),
                .product(
                    name: "Either",
                    package: "either"
                ),
                .product(
                    name: "GitHub Standard",
                    package: "github-standard"
                ),
            ]
        ),
        .testTarget(
            name: "GitHub Users Core Tests",
            dependencies: [
                .target(name: "GitHub Users"),
                .product(
                    name: "Tagged",
                    package: "tagged"
                ),
            ]
        ),
        .target(
            name: "GitHub Workflows",
            dependencies: [
                .product(
                    name: "Async Lifecycle",
                    package: "async"
                ),
                .product(
                    name: "Either",
                    package: "either"
                ),
                .product(
                    name: "GitHub Standard",
                    package: "github-standard"
                ),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    let ecosystem: [SwiftSetting] = [
        .strictMemorySafety(),
        .enableUpcomingFeature("ExistentialAny"),
        .enableUpcomingFeature("InternalImportsByDefault"),
        .enableUpcomingFeature("MemberImportVisibility"),
        .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
        .enableExperimentalFeature("Lifetimes"),
        .enableUpcomingFeature("InferIsolatedConformances"),
    ]

    let package: [SwiftSetting] = []

    target.swiftSettings = (target.swiftSettings ?? []) + ecosystem + package
}
