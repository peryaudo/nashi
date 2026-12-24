// swift-tools-version: 6.0
// SPDX-License-Identifier: Apache-2.0
import PackageDescription

let package = Package(name: "LocalKit", platforms: [.iOS(.v18)],
                      products: [.library(name: "LocalKit", targets: ["LocalKit"])],
                      targets: [.target(name: "LocalKit")])
