// SPDX-License-Identifier: Apache-2.0

import Foundation
import XCTest

final class ProgressTests: XCTestCase {
    func testReentrantObservationAndUnlockedCallbacks() throws {
        let programs = repository.appendingPathComponent("Sources/Foundation/Progress/Tests/Programs")
        let program = try FrameworkBuild.made().program("Progress", in: programs)
        let ended = try executeProgram([program.path], seconds: 20)
        XCTAssertEqual(ended.status, 0, ended.everything)
        XCTAssertFalse(ended.signalled, ended.everything)
        XCTAssertEqual(ended.output, "checks: 12\n")
        XCTAssertEqual(ended.errors, "")
    }
}
