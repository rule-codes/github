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
        .library(name: "GitHub", targets: ["GitHub"]),
        .library(name: "GitHub App", targets: ["GitHub App"]),
        .library(name: "GitHub CLI", targets: ["GitHub CLI"]),
        .library(name: "GitHub HTTP Client", targets: ["GitHub HTTP Client"]),
        .library(name: "GitHub Webhook", targets: ["GitHub Webhook"]),
    ],
    traits: [
        .trait(name: "App", description: "A GitHub App's installation tokens, signed with a key from a file or the keychain"),
        .trait(name: "CLI", description: "A transport that sends GitHub's requests through the GitHub command line, gh api"),
        .trait(name: "HTTPClient", description: "GitHub clients that send their requests over swift-http-client"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/async", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/coder", branch: "main"),
        .package(url: "https://github.com/rule-codes/either", branch: "main"),
        .package(url: "https://github.com/rule-codes/email", branch: "main"),
        .package(url: "https://github.com/rule-codes/environment", branch: "main"),
        .package(url: "https://github.com/rule-codes/file-system", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/http-client",
            branch: "main",
            traits: [.trait(name: "Interface", condition: .when(traits: ["HTTPClient"]))]
        ),
        .package(url: "https://github.com/rule-codes/http-router", branch: "main", traits: ["Interface", "JSON"]),
        .package(url: "https://github.com/rule-codes/interface", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-2104", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3339", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4648", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-6531", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-8288", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9110", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-9945", branch: "main"),
        .package(url: "https://github.com/rule-codes/json", branch: "main"),
        .package(url: "https://github.com/rule-codes/kernel", branch: "main"),
        .package(url: "https://github.com/rule-codes/keychain", branch: "main", traits: ["Process"]),
        .package(url: "https://github.com/rule-codes/operation", branch: "main"),
        .package(url: "https://github.com/rule-codes/order", branch: "main"),
        .package(url: "https://github.com/rule-codes/process", branch: "main"),
        .package(url: "https://github.com/rule-codes/signature", branch: "main"),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
        .package(url: "https://github.com/rule-codes/thread", branch: "main"),
    ],
    targets: [
        .target(
            name: "GitHub",
            dependencies: [
                .product(name: "Async Lifecycle", package: "async"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Coder", package: "coder"),
                .product(name: "Interface", package: "interface"),
                .product(name: "Operation Walk", package: "operation"),
                .product(name: "Operation", package: "operation"),
                .product(name: "HTTP", package: "http-router"),
                .product(name: "HTTP Router", package: "http-router"),
                .product(name: "HTTP Router Interface", package: "http-router"),
                .product(name: "HTTP Router JSON", package: "http-router"),
                .product(name: "HTTP Router Reply", package: "http-router"),
                .product(name: "JSON", package: "json"),
                .product(name: "IETF RFC 2104", package: "ietf-rfc-2104"),
                .product(name: "IETF RFC 8288", package: "ietf-rfc-8288"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "Either", package: "either"),
                .product(name: "Email", package: "email"),
                .product(name: "IETF RFC 3339", package: "ietf-rfc-3339"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "Order", package: "order"),
                .product(name: "Tagged", package: "tagged"),
            ]
        ),
        .target(
            name: "GitHub Webhook",
            dependencies: [
                .target(name: "GitHub")
            ]
        ),
        .testTarget(
            name: "GitHub Webhook Tests",
            dependencies: [
                .target(name: "GitHub"),
                .target(name: "GitHub Webhook"),
            ]
        ),
        .testTarget(
            name: "GitHub Tests",
            dependencies: [
                .target(name: "GitHub"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Interface", package: "interface"),
                .product(name: "Interface Test Support", package: "interface"),
                .product(name: "Operation Walk", package: "operation"),
                .product(name: "HTTP", package: "http-router"),
                .product(name: "HTTP Router", package: "http-router"),
                .product(name: "HTTP Router Interface", package: "http-router"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "JSON", package: "json"),
                .product(name: "Operation", package: "operation"),
                .product(name: "Async Lifecycle", package: "async"),
                .product(name: "Either", package: "either"),
                .product(name: "Email", package: "email"),
                .product(name: "IETF RFC 3339", package: "ietf-rfc-3339"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 6531", package: "ietf-rfc-6531"),
                .product(name: "Order", package: "order"),
                .product(name: "Tagged", package: "tagged"),
            ]
        ),
        .target(
            name: "GitHub App",
            dependencies: [
                .target(name: "GitHub"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Either", package: "either"),
                .product(name: "Environment", package: "environment"),
                .product(name: "File System", package: "file-system"),
                .product(name: "JSON", package: "json"),
                .product(name: "Kernel Core", package: "kernel"),
                .product(
                    name: "ISO 9945 Kernel Time",
                    package: "iso-9945",
                    condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux])
                ),
                .product(name: "Keychain Process", package: "keychain"),
                .product(name: "Process", package: "process"),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648"),
                .product(name: "Signature", package: "signature"),
            ]
        ),
        .testTarget(
            name: "GitHub App Tests",
            dependencies: [
                .target(name: "GitHub App"),
                .product(name: "File System", package: "file-system"),
            ]
        ),
        .target(
            name: "GitHub CLI",
            dependencies: [
                .target(name: "GitHub"),
                .product(name: "Byte", package: "byte"),
                .product(name: "File System", package: "file-system"),
                .product(name: "HTTP", package: "http-router"),
                .product(name: "HTTP Router", package: "http-router"),
                .product(name: "HTTP Router Interface", package: "http-router"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "Process", package: "process"),
                .product(name: "Either", package: "either"),
                .product(name: "Thread", package: "thread"),
            ]
        ),
        .testTarget(
            name: "GitHub CLI Tests",
            dependencies: [
                .target(name: "GitHub CLI"),
                .product(name: "Byte", package: "byte"),
                .product(name: "HTTP", package: "http-router"),
                .product(name: "HTTP Router", package: "http-router"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
            ]
        ),
        .target(
            name: "GitHub HTTP Client",
            dependencies: [
                .target(name: "GitHub"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Async Lifecycle", package: "async"),
                .product(name: "Either", package: "either"),
                .product(name: "HTTP", package: "http-router"),
                .product(name: "HTTP Router", package: "http-router"),
                .product(name: "HTTP Router Interface", package: "http-router"),
                .product(name: "HTTP Client", package: "http-client"),
                .product(name: "HTTP Client Interface", package: "http-client"),
                .product(name: "Interface", package: "interface"),
                .product(name: "Operation Walk", package: "operation"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "Tagged", package: "tagged"),
            ]
        ),
        .testTarget(
            name: "GitHub HTTP Client Tests",
            dependencies: [
                .target(name: "GitHub HTTP Client"),
                .product(name: "Byte", package: "byte"),
                .product(name: "HTTP", package: "http-router"),
                .product(name: "HTTP Client", package: "http-client"),
                .product(name: "JSON", package: "json"),
                .product(name: "IETF RFC 3339", package: "ietf-rfc-3339"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "Tagged", package: "tagged"),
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
