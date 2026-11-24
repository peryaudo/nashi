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
        // The Linux probe host. conformance/ProbeKit/Linux/runner.py copies the probes and their
        // table into Host/Stage before it asks for a build; every framework module a probe may
        // import is a dependency here.
        .executableTarget(name: "ProbeHost", dependencies: ["ProbeKit", "NashiRuntime"], path: "conformance/ProbeKit/Linux/Host"),
    ]
)
