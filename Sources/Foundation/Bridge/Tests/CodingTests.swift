// SPDX-License-Identifier: Apache-2.0
// Target coverage for the NSCoding carrier (ADR-0055).

import Foundation
import XCTest

private let codingPrograms = repository.appendingPathComponent("Sources/Foundation/Coding/Tests/Programs")

final class CodingTests: XCTestCase {
    func testPrimitivesSequentialCodingAndFailures() throws {
        try expectChecks(51, of: try FrameworkBuild.made().program("Coders", in: codingPrograms))
    }

    func testObjectGraphsClassChecksAndCodingMembers() throws {
        try expectChecks(43, of: try FrameworkBuild.made().program("Archives", in: codingPrograms))
    }

    func testInvalidOperationsEndTheProcess() throws {
        let program = try FrameworkBuild.made().program("Coders", in: codingPrograms)
        for argument in ["empty-reader", "format", "finish", "array", "fail", "conditional", "read"] {
            let ended = try execute([program.path, argument], seconds: 120)
            XCTAssertTrue(ended.signalled, "\(argument) returned \(ended.status)")
            XCTAssertEqual(ended.output, "", argument)
            XCTAssertFalse(ended.errors.contains("nashi: unimplemented API reached:"), ended.errors)
        }
        let normal = try execute([program.path, "nothing"], seconds: 120)
        XCTAssertEqual(normal.status, 0)
        XCTAssertEqual(normal.output, "returned from nothing\n")
        XCTAssertEqual(normal.errors, "")
    }
}
