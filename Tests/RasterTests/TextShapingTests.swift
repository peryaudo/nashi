// SPDX-License-Identifier: Apache-2.0

import Foundation
import XCTest

final class TextShapingTests: XCTestCase {
    func testTextShapingWithLiberationSans() throws {
        let repository = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
        let scratch = FileManager.default.temporaryDirectory.appendingPathComponent("nashi-text-shaping-\(UUID())")
        try FileManager.default.createDirectory(at: scratch, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: scratch) }
        let frameworks = try TargetTestBuild.frameworks(in: repository, scratch: scratch)
        struct TargetFlags: Decodable {
            let swiftc: String
            let triple: String
            let swiftc_flags: [String]
            let link_flags: [String]
        }
        let target = try JSONDecoder().decode(TargetFlags.self, from: Data(contentsOf: frameworks.appendingPathComponent("flags.json")))
        struct TextFlags: Decodable {
            let swiftc_flags: [String]
            let link_flags: [String]
        }
        let build = try execute([repository.appendingPathComponent("tools/build-harfbuzz").path])
        guard build.status == 0 && !build.signalled && build.errors.isEmpty else {
            throw TestFailure(description: "HarfBuzz build status \(build.status): \(build.everything)")
        }
        let flags = try JSONDecoder().decode(TextFlags.self, from: Data(build.output.utf8))
        let source = repository.appendingPathComponent("Sources/ObjCRuntime/Tests/Programs/TextShaping/main.swift")
        let executable = scratch.appendingPathComponent("TextShaping")
        let command = [target.swiftc, "-target", target.triple] + target.swiftc_flags + flags.swiftc_flags
            + ["-module-name", "TextShaping", source.path] + target.link_flags + flags.link_flags + ["-o", executable.path]
        let compiled = try execute(command, in: scratch)
        guard compiled.silentSuccess else {
            throw TestFailure(description: "Text shaping program build status \(compiled.status): \(compiled.everything)")
        }
        let dependencies = try execute(["/usr/bin/env", "ldd", executable.path])
        XCTAssertEqual(dependencies.status, 0, dependencies.everything)
        XCTAssertEqual(dependencies.errors, "")
        XCTAssertFalse(dependencies.output.contains("not found"))
        for forbidden in ["libharfbuzz", "libglib-2.0", "libgraphite2"] {
            XCTAssertFalse(dependencies.output.contains(forbidden), dependencies.output)
        }
        for weight in ["Regular", "Bold"] {
            let font = repository.appendingPathComponent("conformance/fonts/LiberationSans-\(weight).ttf")
            let ended = try execute([executable.path, font.path])
            XCTAssertEqual(ended.status, 0, ended.everything)
            XCTAssertFalse(ended.signalled)
            XCTAssertEqual(ended.output, "shaped and measured AV\n")
            XCTAssertEqual(ended.errors, "")
        }
    }
}
