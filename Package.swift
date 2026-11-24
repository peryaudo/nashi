// swift-tools-version:6.0
// SPDX-License-Identifier: Apache-2.0
import PackageDescription

let package = Package(
    name: "Nashi",
    products: [
        .library(name: "NashiRuntime", targets: ["NashiRuntime"]),
    ],
    targets: [
        .target(name: "NashiRuntime"),
        .testTarget(name: "NashiRuntimeTests", dependencies: ["NashiRuntime"]),
        .target(name: "ProbeKit", path: "conformance/ProbeKit/Sources"),
        .testTarget(name: "ProbeKitTests", dependencies: ["ProbeKit"], path: "conformance/ProbeKit/Tests"),
        .target(name: "OracleHostCore", dependencies: ["ProbeKit"], path: "oracle/OracleHost/Sources/Core"),
        .testTarget(name: "OracleHostCoreTests", dependencies: ["OracleHostCore", "ProbeKit"], path: "oracle/OracleHost/Tests"),
        // The Linux probe host and its stage. conformance/ProbeKit/Linux/runner.py copies the probes
        // and their table into Stage for the one build it asks for and takes them away again;
        // every framework module a probe may import is a dependency of ProbeStage.
        .target(name: "ProbeStage", dependencies: ["ProbeKit", "NashiRuntime"], path: "conformance/ProbeKit/Linux/Stage"),
        .executableTarget(name: "ProbeHost", dependencies: ["ProbeKit", "ProbeStage"], path: "conformance/ProbeKit/Linux/Host",
                          sources: ["main.swift"]),
    ]
)
