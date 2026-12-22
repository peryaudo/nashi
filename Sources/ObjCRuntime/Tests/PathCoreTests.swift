// SPDX-License-Identifier: Apache-2.0

import Foundation
import XCTest

final class PathCoreTests: FrameworkTestCase {
    func testBitmapPathCoverage() throws {
        let target = try frameworks()
        let programs = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("Programs")
        let program = try target.program("BitmapPathCoverage", in: programs)
        try expectChecks(22, of: program)
        for (member, arguments) in [
            ("CGContext.setLineWidth(_:)", ["nan-width", "infinite-width", "negative-infinite-width"]),
            ("CGContext.setMiterLimit(_:)", ["nan-limit", "infinite-limit"]),
            ("CGContext.setLineDash(phase:lengths:)",
             ["nan-phase", "infinite-phase", "nan-length", "infinite-length", "overflow-period"])
        ] {
            for argument in arguments {
                try expectUnimplemented(member, of: program, reaching: argument)
            }
        }
    }

    func testBitmapPatterns() throws {
        let target = try frameworks()
        let programs = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("Programs")
        let program = try target.program("Patterns", in: programs)
        try expectChecks(20, of: program)
        try expectUnimplemented("CGPatternCallbacks.drawPattern", of: program, reaching: "capturing-draw")
        try expectUnimplemented("CGPatternCallbacks.releaseInfo", of: program, reaching: "capturing-release")
        for argument in ["nan-bounds", "infinite-bounds", "nan-matrix", "nan-step", "infinite-step",
                         "tiny-step", "huge-cell", "nan-phase"] {
            try expectUnimplemented("CGContext.setFillPattern(_:colorComponents:)", of: program,
                                    reaching: argument)
        }
    }

    func testPathArithmetic() throws {
        let target = try frameworks()
        let work = try target.fresh("path-core")
        let repository = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
        let source = repository.appendingPathComponent("Sources/CoreGraphics/PathCore.swift")
        let tests = repository.appendingPathComponent("Sources/ObjCRuntime/Tests/Programs/PathCore/main.swift")
        let program = work.appendingPathComponent("path-core")
        // Compile the internal arithmetic in the test executable using the same
        // geometry types as the framework, without exporting any test entry points.
        let command = [target.flags.swiftc, "-target", target.flags.triple] + target.flags.swiftc_flags
            + ["-Xfrontend", "-import-module", "-Xfrontend", "CoreGraphics", source.path, tests.path]
            + target.flags.link_flags + ["-o", program.path]
        let ended = try execute(command, in: work)
        XCTAssertTrue(ended.silentSuccess, "status \(ended.status)\n\(ended.everything)")
        guard ended.silentSuccess else { return }
        try expectChecks(38, of: program)
        for argument in ["nan-tolerance", "infinite-tolerance", "zero-tolerance", "negative-tolerance",
                         "nonfinite-point", "nonfinite-radius", "invalid-sweep"] {
            let invalid = try execute([program.path, argument], in: work)
            XCTAssertTrue(invalid.signalled && invalid.status != 0, "expected a precondition trap for \(argument)")
        }
    }
}
