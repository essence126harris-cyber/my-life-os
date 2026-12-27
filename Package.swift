// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MyLifeOSNative",
    platforms: [
        .iOS(.v16),
        .macOS(.v13)
    ],
    products: [
        .library(name: "MyLifeOSNative", targets: ["MyLifeOSNative"])
    ],
    targets: [
        .target(
            name: "MyLifeOSNative",
            path: "ios/NativeScaffold"
        ),
        .testTarget(
            name: "MyLifeOSNativeTests",
            dependencies: ["MyLifeOSNative"],
            path: "ios/NativeScaffoldTests"
        )
    ]
)
