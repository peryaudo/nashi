// swift-tools-version: 6.0
// SPDX-License-Identifier: Apache-2.0
import PackageDescription

let package = Package(
    name: "LaunchResign",
    platforms: [.iOS(.v18)],
    targets: [.executableTarget(name: "LaunchResign")],
    swiftLanguageModes: [.v5]
)
