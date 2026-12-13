// SPDX-License-Identifier: Apache-2.0
// Target coverage for the NSCoding carrier (ADR-0055).

import Foundation
import XCTest

private let codingPrograms = repository.appendingPathComponent("Sources/Foundation/Coding/Tests/Programs")

final class CodingTests: XCTestCase {
    func testPrimitivesSequentialCodingAndFailures() throws {
        try expectChecks(69, of: try FrameworkBuild.made().program("Coders", in: codingPrograms))
    }

    func testObjectGraphsClassChecksAndCodingMembers() throws {
        try expectChecks(65, of: try FrameworkBuild.made().program("Archives", in: codingPrograms))
    }

    func testKeyedValueMethodsRejectPointers() throws {
        let program = try FrameworkBuild.made().program("Coders", in: codingPrograms)
        let pointerTypes = ["@", "r@\"NSString\"", "@?", "#", ":", "*", "^v", "{Box=[1^i]}", "(Choice=Q@)"]
        let arguments = pointerTypes.flatMap { ["encode-" + $0, "decode-" + $0, "value-" + $0] }
        for argument in arguments + ["encode-array", "decode-array", "archive-pointer", "archive-nonretained"] {
            let ended = try execute([program.path, argument], seconds: 120)
            XCTAssertTrue(ended.signalled, "\(argument) returned \(ended.status)")
            XCTAssertEqual(ended.output, "", argument)
            XCTAssertTrue(ended.errors.contains("Fatal error: Cannot archive pointer values by copying bytes\n"), argument)
        }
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
