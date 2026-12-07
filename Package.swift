// swift-tools-version: 6.4

import PackageDescription

// agent-skills — parsing and validating canonical agent-skill
// documents: closed YAML frontmatter carrying only `name` and
// `description`, a non-empty body, and the canonical limits. Policy
// about where skills live belongs to the packages that use it.
let package = Package(
    name: "agent-skills",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "Agent Skills",
            targets: ["Agent Skills"]
        )
    ],
    targets: [
        .target(
            name: "Agent Skills"
        ),
        .testTarget(
            name: "Agent Skills Tests",
            dependencies: [
                .target(name: "Agent Skills")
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
