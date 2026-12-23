// SPDX-License-Identifier: Apache-2.0

// The set operations of CGPath in the target's CoreGraphics, their regions against point
// samples of the operands, and the rules its memo takes from the fuzzer's cases.

import Foundation
import XCTest

final class PathSetsTests: FrameworkTestCase {
    func testRegionsAgainstPointSamples() throws {
        let target = try frameworks()
        let work = try target.fresh("path-sets")
        let source = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("Programs/PathSets/main.swift")
        let program = work.appendingPathComponent("path-sets")
        let command = [target.flags.swiftc, "-target", target.flags.triple] + target.flags.swiftc_flags
            + [source.path] + target.flags.link_flags + ["-o", program.path]
        let ended = try execute(command, in: work)
        XCTAssertTrue(ended.silentSuccess, "status \(ended.status)\n\(ended.everything)")
        guard ended.silentSuccess else { return }
        try expectChecks(439, of: program)
    }
}
