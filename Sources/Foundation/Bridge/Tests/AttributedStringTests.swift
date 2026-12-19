// SPDX-License-Identifier: Apache-2.0
import Foundation
import XCTest

final class AttributedStringTests: XCTestCase {
    func testDerivedMembersUseSubclassPrimitives() throws {
        let programs = repository.appendingPathComponent("Sources/Foundation/AttributedString/Tests/Programs")
        try expectChecks(24, of: try FrameworkBuild.made().program("AttributedStringPrimitives", in: programs))
    }

    func testReentrantReadsReverseDeletionAndStoredValueIdentity() throws {
        let programs = repository.appendingPathComponent("Sources/Foundation/AttributedString/Tests/Programs")
        try expectChecks(29, of: try FrameworkBuild.made().program("AttributedStrings", in: programs))
    }

    func testOverflowingUTF16RangeEndsTheProcess() throws {
        let programs = repository.appendingPathComponent("Sources/Foundation/AttributedString/Tests/Programs")
        let program = try FrameworkBuild.made().program("AttributedStrings", in: programs)
        let ended = try executeProgram([program.path, "range-overflow"])
        XCTAssertTrue(ended.signalled, "status \(ended.status)")
        XCTAssertEqual(ended.output, "")
    }
}
