// swift-tools-version:6.0
// SPDX-License-Identifier: Apache-2.0
import Foundation
import PackageDescription

// swift-syntax is taken from the toolchain itself (ADR-0019): the directory beside the compiler
// that holds the SwiftSyntax and SwiftParser modules and their shared libraries.
func toolchainHostLibraries() -> String {
    for directory in (ProcessInfo.processInfo.environment["PATH"] ?? "").split(separator: ":") {
        let compiler = String(directory) + "/swiftc"
        if FileManager.default.isExecutableFile(atPath: compiler) {
            let bin = URL(fileURLWithPath: compiler).resolvingSymlinksInPath().deletingLastPathComponent()
            return bin.deletingLastPathComponent().appendingPathComponent("lib/swift/host").path
        }
    }
    fatalError("Package.swift: no swiftc on PATH, so the toolchain's swift-syntax cannot be found")
}

let hostLibraries = toolchainHostLibraries()
let importsSwiftSyntax: [SwiftSetting] = [.unsafeFlags(["-I", hostLibraries])]

let package = Package(
    name: "Nashi",
    products: [
        .library(name: "NashiRuntime", targets: ["NashiRuntime"]),
    ],
    targets: [
        .target(name: "NashiRuntime"),
        .testTarget(name: "NashiRuntimeTests", dependencies: ["NashiRuntime"]),
        .target(name: "CNashiPSL", path: "ThirdParty/libpsl",
                sources: ["src/psl.c", "src/lookup_string_in_fixed_set.c"],
                cSettings: [.headerSearchPath("src"), .define("HAVE_CONFIG_H", to: "1")]),
        .testTarget(name: "PublicSuffixTests", dependencies: ["CNashiPSL"]),
        // The polygon engine of Clipper2 and the C interface CoreGraphics takes it by (ADR-0289).
        // USINGZ gives every vertex the tag of that interface; both targets need it alike.
        .target(name: "Clipper2", path: "ThirdParty/clipper2", sources: ["src/clipper.engine.cpp"],
                publicHeadersPath: "include", cxxSettings: [.define("USINGZ")]),
        .target(name: "CNashiClipper", dependencies: ["Clipper2"], path: "Sources/CoreGraphics/Clipper",
                sources: ["shim.cpp"], publicHeadersPath: ".", cxxSettings: [.define("USINGZ")]),
        .testTarget(name: "ClipperTests", dependencies: ["CNashiClipper"]),
        // The table from Apple's symbol names to the icons of ThirdParty/material-symbols and the reader
        // of their files (PROMPT.md §2.2 item 10). Sources/UIKit/build-module compiles the same sources
        // into UIKit and copies the icons beside its library.
        .target(name: "SystemIcons", path: "Sources/UIKit/SystemIcons", exclude: ["Tests"]),
        .testTarget(name: "SystemIconsTests", dependencies: ["SystemIcons"], path: "Sources/UIKit/SystemIcons/Tests"),
        // The C interfaces of the system's libcurl and of the vendored miniaudio (ADR-0313), which
        // Sources/ObjCRuntime/build-frameworks builds for the Nashi target.
        .systemLibrary(name: "CLibcurl", path: "Sources/Foundation/Curl/System", pkgConfig: "libcurl",
                       providers: [.apt(["libcurl4-openssl-dev"])]),
        .target(name: "CNashiCurl", dependencies: ["CLibcurl"], path: "Sources/Foundation/Curl",
                exclude: ["System"], sources: ["shim.c"], publicHeadersPath: "."),
        .testTarget(name: "CurlTests", dependencies: ["CNashiCurl"]),
        .target(name: "CNashiAudio", path: "Sources/ObjCRuntime/AudioBackend", exclude: ["aac.c"], sources: ["shim.c"], publicHeadersPath: ".",
                cSettings: [.headerSearchPath("../../../ThirdParty/miniaudio")]),
        .testTarget(name: "MiniaudioTests", dependencies: ["CNashiAudio"]),
        // The C interface of the system's libcrypto for CryptoKit (ADR-0313), which
        // Sources/ObjCRuntime/build-frameworks builds for the Nashi target.
        .systemLibrary(name: "CLibcrypto", path: "Sources/CryptoKit/Crypto/System", pkgConfig: "libcrypto",
                       providers: [.apt(["libssl-dev"])]),
        .target(name: "CNashiCrypto", dependencies: ["CLibcrypto"], path: "Sources/CryptoKit/Crypto",
                exclude: ["System"], sources: ["shim.c"], publicHeadersPath: "."),
        .testTarget(name: "CryptoTests", dependencies: ["CNashiCrypto"]),
        // The system's SQLite as the module SQLite3 and the store layer on it (ADR-0350), which
        // Sources/ObjCRuntime/build-frameworks and tools/build build for the Nashi target too.
        .systemLibrary(name: "SQLite3", path: "Sources/NashiStore/SQLite3", pkgConfig: "sqlite3",
                       providers: [.apt(["libsqlite3-dev"])]),
        .target(name: "NashiStore", dependencies: ["SQLite3"], exclude: ["SQLite3"]),
        .testTarget(name: "NashiStoreTests", dependencies: ["NashiStore"]),
        // The framework modules, each named as Apple's is (PROMPT.md §6.1). Besides Combine, those of
        // harness/target_modules.py, all but NashiStore above, are built for the Nashi target alone and have no target here:
        // the official toolchain cannot compile what imports Nashi's Foundation (ADR-0315).
        .target(name: "Combine", dependencies: ["NashiRuntime"]),
        // ObjectiveC (Sources/ObjCRuntime) and Foundation (Sources/Foundation) need Objective-C interop,
        // which the official toolchain that builds this package does not have: Sources/ObjCRuntime/build-frameworks
        // builds them, CoreGraphics (which Foundation re-exports), ImageIO, and CoreFoundation for the Nashi
        // target with Nashi's compilers. The package holds their tests, which run that
        // build and the programs below each part's Tests/Programs against it. The tests of the bridge lie in their
        // part of Foundation, as a target of their own with a build of their own: a test target that another one
        // depends on is no longer run.
        .testTarget(name: "ObjCFrameworkTests", path: "Sources/ObjCRuntime/Tests", exclude: ["Programs"]),
        .testTarget(name: "FoundationBridgeTests", path: "Sources/Foundation/Bridge/Tests", exclude: ["Programs"]),
        // QuartzCore and UIKit are built for the Nashi target by Sources/UIKit/build-module on
        // top of that build. tools/build then builds NashiHost and the nashi command.
        // The package holds the framework import tests.
        .testTarget(name: "UIKitTests", path: "Sources/UIKit/Tests"),
        .systemLibrary(name: "CNashiPNG", path: "Sources/NashiHost/PNG", pkgConfig: "libpng",
                       providers: [.apt(["libpng-dev", "zlib1g-dev"])]),
        .testTarget(name: "PNGTests", dependencies: ["CNashiPNG"]),
        .systemLibrary(name: "CNashiFreeType", path: "Sources/CoreGraphics/FreeType", pkgConfig: "freetype2",
                       providers: [.apt(["libfreetype-dev"])]),
        .systemLibrary(name: "CNashiPixman", path: "Sources/CoreGraphics/Pixman", pkgConfig: "pixman-1",
                       providers: [.apt(["libpixman-1-dev"])]),
        .testTarget(name: "RasterTests", dependencies: ["CNashiFreeType", "CNashiPixman"]),
        .target(name: "ProbeKit", path: "conformance/ProbeKit/Sources"),
        .testTarget(name: "ProbeKitTests", dependencies: ["ProbeKit"], path: "conformance/ProbeKit/Tests"),
        .target(name: "OracleHostCore", dependencies: ["ProbeKit"], path: "oracle/OracleHost/Sources/Core"),
        .testTarget(name: "OracleHostCoreTests", dependencies: ["OracleHostCore", "ProbeKit"], path: "oracle/OracleHost/Tests"),
        // The Linux probe host and its stage. conformance/ProbeKit/Linux/runner.py copies the probes
        // and their table into Stage for the one build it asks for and takes them away again;
        // every framework module a probe may import is a dependency of ProbeStage.
        .target(name: "ProbeStage", dependencies: ["ProbeKit", "NashiRuntime", "Combine"], path: "conformance/ProbeKit/Linux/Stage"),
        .executableTarget(name: "ProbeHost", dependencies: ["ProbeKit", "ProbeStage"], path: "conformance/ProbeKit/Linux/Host",
                          sources: ["main.swift"]),
        .target(name: "ApiUsageCore", path: "tools/api-usage/Sources/ApiUsageCore", swiftSettings: importsSwiftSyntax,
                linkerSettings: [
                    .unsafeFlags(["-L", hostLibraries, "-Xlinker", "-rpath", "-Xlinker", hostLibraries]),
                    .linkedLibrary("SwiftSyntax"), .linkedLibrary("SwiftParser"),
                ]),
        .executableTarget(name: "api-usage", dependencies: ["ApiUsageCore"], path: "tools/api-usage/Sources/api-usage",
                          swiftSettings: importsSwiftSyntax),
        .testTarget(name: "ApiUsageTests", dependencies: ["ApiUsageCore"], path: "tools/api-usage/Tests", swiftSettings: importsSwiftSyntax),
        // Which records of a probe hold pixels of a decoded JPEG, for tools/comparator.
        .executableTarget(name: "jpeg-flow", path: "tools/jpeg-flow/Sources/JpegFlow", swiftSettings: importsSwiftSyntax,
                          linkerSettings: [
                              .unsafeFlags(["-L", hostLibraries, "-Xlinker", "-rpath", "-Xlinker", hostLibraries]),
                              .linkedLibrary("SwiftSyntax"), .linkedLibrary("SwiftParser"),
                          ]),
        // The public declarations, silent stubs and comments of Swift sources, for tools/lint-integrity.
        .target(name: "SwiftDeclsCore", path: "tools/swift-decls/Sources/SwiftDeclsCore", swiftSettings: importsSwiftSyntax,
                linkerSettings: [
                    .unsafeFlags(["-L", hostLibraries, "-Xlinker", "-rpath", "-Xlinker", hostLibraries]),
                    .linkedLibrary("SwiftSyntax"), .linkedLibrary("SwiftParser"),
                ]),
        .executableTarget(name: "swift-decls", dependencies: ["SwiftDeclsCore"], path: "tools/swift-decls/Sources/swift-decls",
                          swiftSettings: importsSwiftSyntax),
        .testTarget(name: "SwiftDeclsTests", dependencies: ["SwiftDeclsCore"], path: "tools/swift-decls/Tests", swiftSettings: importsSwiftSyntax),
    ],
    cxxLanguageStandard: .cxx17
)
