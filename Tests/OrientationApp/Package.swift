// swift-tools-version: 6.0
// SPDX-License-Identifier: Apache-2.0
import PackageDescription

let package = Package(
    name: "Orientation",
    platforms: [.iOS(.v18)],
    targets: [.executableTarget(name: "Orientation")],
    swiftLanguageModes: [.v5]
)
