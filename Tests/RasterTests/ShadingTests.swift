// SPDX-License-Identifier: Apache-2.0

import Foundation
import XCTest

final class ShadingTests: XCTestCase {
    func testAFunctionUndefinedBeyondTheRampDraws() throws {
        let repository = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
        let scratch = FileManager.default.temporaryDirectory.appendingPathComponent("nashi-shading-\(UUID())")
        try FileManager.default.createDirectory(at: scratch, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: scratch) }
        let frameworks = try TargetTestBuild.frameworks(in: repository, scratch: scratch)
        struct TargetFlags: Decodable {
            let swiftc: String
            let triple: String
            let swiftc_flags: [String]
            let link_flags: [String]
        }
        let target = try JSONDecoder().decode(
            TargetFlags.self, from: Data(contentsOf: frameworks.appendingPathComponent("flags.json")))
        let source = repository.appendingPathComponent("Sources/ObjCRuntime/Tests/Programs/Shading/main.swift")
        let executable = scratch.appendingPathComponent("Shading")
        let command = [target.swiftc, "-target", target.triple] + target.swiftc_flags
            + ["-module-name", "Shading", source.path] + target.link_flags + ["-o", executable.path]
        let compiled = try execute(command, in: scratch)
        guard compiled.silentSuccess else {
            throw TestFailure(description: "Shading program build status \(compiled.status): \(compiled.everything)")
        }
        let ended = try execute([executable.path])
        XCTAssertEqual(ended.status, 0, ended.everything)
        XCTAssertFalse(ended.signalled)
        // The parameter at x 32 is the center of cell 24 of 46.
        XCTAssertEqual(ended.output, """
            0 0 0 0
            182 178 0 255
            0 0 0 0
            0 255 0 255
            182 178 0 255
            255 0 0 255

            """)
        XCTAssertEqual(ended.errors, "")
        let shadowed = try execute([executable.path, "shadow"])
        XCTAssertTrue(shadowed.signalled, shadowed.everything)
        XCTAssertEqual(shadowed.output, "")
        XCTAssertTrue(shadowed.errors.contains("CGContext.setShadow(offset:blur:color:)"), shadowed.everything)
    }
}
