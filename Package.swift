// swift-tools-version: 5.10

import PackageDescription

let package = Package(
    name: "Mac-In-Mac",
    platforms: [
        .macOS(.v14)
    ],
    targets: [
        .target(
            name: "Common",
            path: "Sources/Common"
        ),
        .executableTarget(
            name: "InstallationTool",
            dependencies: ["Common"],
            path: "Sources/InstallationTool"
        ),
        .executableTarget(
            name: "MacOSVirtualMachineApp",
            dependencies: ["Common"],
            path: "Sources/MacOSVirtualMachineApp"
        ),
    ]
)
