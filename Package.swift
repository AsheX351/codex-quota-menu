// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "CodexQuotaMenu",
    platforms: [
        .macOS(.v15)
    ],
    products: [
        .executable(name: "codex-quota-menu", targets: ["CodexQuotaMenu"])
    ],
    targets: [
        .executableTarget(
            name: "CodexQuotaMenu",
            dependencies: [],
            path: "Sources"
        )
    ]
)
