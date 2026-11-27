// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SharedCore",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        // 业务模型/存储用静态库即可；App Intent 源码在 SharedIntents/ 由 App+Widget 双 target 编译
        .library(name: "SharedCore", targets: ["SharedCore"])
    ],
    targets: [
        .target(
            name: "SharedCore",
            resources: [
                .process("Resources")
            ]
        ),
        .testTarget(
            name: "SharedCoreTests",
            dependencies: ["SharedCore"]
        )
    ]
)
