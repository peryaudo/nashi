// swift-tools-version: 6.0
// SPDX-License-Identifier: Apache-2.0
import PackageDescription

let package = Package(
    name: "MinimalApp",
    platforms: [.iOS(.v18)],
    targets: [.executableTarget(name: "MinimalApp")]
)
