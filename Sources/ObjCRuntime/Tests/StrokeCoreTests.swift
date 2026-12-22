// SPDX-License-Identifier: Apache-2.0

import Foundation
import XCTest

final class StrokeCoreTests: FrameworkTestCase {
    func testStrokeArithmetic() throws {
        let target = try frameworks()
        let work = try target.fresh("stroke-core")
        let repository = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
        let sources = ["Sources/CoreGraphics/PathCore.swift", "Sources/CoreGraphics/StrokeCore.swift",
                       "Sources/ObjCRuntime/Tests/Programs/StrokeCore/main.swift"]
            .map { repository.appendingPathComponent($0).path }
        let program = work.appendingPathComponent("stroke-core")
        let command = [target.flags.swiftc, "-target", target.flags.triple] + target.flags.swiftc_flags
            + ["-Xfrontend", "-import-module", "-Xfrontend", "CoreGraphics"] + sources
            + target.flags.link_flags + ["-o", program.path]
        let ended = try execute(command, in: work)
        XCTAssertTrue(ended.silentSuccess, "status \(ended.status)\n\(ended.everything)")
        guard ended.silentSuccess else { return }
        try expectChecks(58, of: program)
        for argument in ["negative-width", "nan-width", "infinite-width", "nan-limit", "infinite-limit",
                         "nan-phase", "infinite-phase", "negative-dash", "nan-dash", "infinite-dash",
                         "zero-period", "overflow-period", "zero-tolerance", "negative-tolerance",
                         "nan-tolerance", "infinite-tolerance", "fine-dash"] {
            let invalid = try execute([program.path, argument], in: work)
            XCTAssertTrue(invalid.signalled && invalid.status != 0, "expected a precondition trap for \(argument)")
        }
    }

    func testDerivedZeroDashes() throws {
        let target = try frameworks()
        let work = try target.fresh("path-derived")
        let source = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("Programs/PathDerived/main.swift")
        let program = work.appendingPathComponent("path-derived")
        let command = [target.flags.swiftc, "-target", target.flags.triple] + target.flags.swiftc_flags
            + [source.path] + target.flags.link_flags + ["-o", program.path]
        let ended = try execute(command, in: work)
        XCTAssertTrue(ended.silentSuccess, "status \(ended.status)\n\(ended.everything)")
        guard ended.silentSuccess else { return }
        try expectChecks(13, of: program)
        let dashing = "CGPath.copy(dashingWithPhase:lengths:transform:)"
        for argument in ["infinite-phase", "negative-phase-infinite-gap", "overflowing-segment"] {
            try expectUnimplemented(dashing, of: program, reaching: argument)
        }
        for argument in ["twice-through-vertex", "crossing-at-vertex", "huge-square", "huge-crossing",
                         "tiny-crossing", "nan-control"] {
            try expectUnimplemented("CGPath.componentsSeparated(using:)", of: program, reaching: argument)
        }
    }
}
