// SPDX-License-Identifier: Apache-2.0

// Tests of Formatter, ISO8601DateFormatter and NumberFormatter on the Nashi target (Sources/Foundation/Formatter)
// beside the probes of Foundation/ISO8601DateFormatter, which judge everything the oracle
// recorded: every option set, instants and zones it did not record, the choices the spec memo
// names under "Not probed", calls that end the process, and abstract Formatter members.
// They lie in this target because it is the one of Foundation that the package
// holds; they share its one build of the modules (FrameworkBuild.swift).

import Foundation
import XCTest

private let formatterPrograms = repository.appendingPathComponent("Sources/Foundation/Formatter/Tests/Programs")

final class FormatterTests: XCTestCase {
    /// Every option set, round trips in other zones, and the unobserved choices.
    func testOptionSetsRoundTripsAndTheRecordedChoices() throws {
        try expectChecks(7086, of: try FrameworkBuild.made().program("Formatters", in: formatterPrograms))
    }

    /// Options with a bit that no constant names end the process in the setter, with a message
    /// that names the member, and are not an unimplemented member.
    func testUnlistedOptionBitsEndTheProcess() throws {
        let program = try FrameworkBuild.made().program("Formatters", in: formatterPrograms)
        let message = "Fatal error: ISO8601DateFormatter.formatOptions: the value must be empty or made of the named options only"
        for argument in ["unlisted-bit-3", "unlisted-bit-20"] {
            let ended = try executeProgram([program.path, argument])
            XCTAssertTrue(ended.signalled, "\(argument): status \(ended.status)")
            XCTAssertEqual(ended.output, "", argument)
            XCTAssertTrue(ended.errors.contains(message), "\(argument): \(ended.errors)")
            XCTAssertFalse(ended.errors.contains("unimplemented API"), "\(argument): \(ended.errors)")
        }
    }

    func testNumberRangeOutsideStringTerminates() throws {
        let program = try FrameworkBuild.made().program("Formatters", in: formatterPrograms)
        for argument in ["number-too-long", "number-past-end", "number-range-overflow",
                         "number-negative-start", "number-negative-length"] {
            let ended = try executeProgram([program.path, argument])
            XCTAssertTrue(ended.signalled, "\(argument): status \(ended.status)")
            XCTAssertEqual(ended.output, "", argument)
            XCTAssertTrue(ended.errors.contains("NumberFormatter.getObjectValue: range outside the string"), ended.errors)
        }
    }

    func testCodingMembersAndTheBaseCopyAreUnimplemented() throws {
        let program = try FrameworkBuild.made().program("Formatters", in: formatterPrograms)
        let cases = [("formatter-init-coder", "Formatter.init(coder:)"), ("formatter-encode-with", "Formatter.encode(with:)"),
                     ("formatter-copy", "Formatter.copy(with:)")]
        for (argument, api) in cases {
            try expectUnimplemented(api, of: program, reaching: argument)
        }
    }

    func testISO8601CodingRejectsNonKeyedCoder() throws {
        let program = try FrameworkBuild.made().program("Formatters", in: formatterPrograms)
        let message = "Fatal error: NSCoder decoding failure: Error Domain=NSCocoaErrorDomain Code=4864 "
        for argument in ["init-coder", "encode-with"] {
            let ended = try executeProgram([program.path, argument])
            XCTAssertTrue(ended.signalled, "\(argument): status \(ended.status)")
            XCTAssertEqual(ended.output, "", argument)
            XCTAssertTrue(ended.errors.contains(message), "\(argument): \(ended.errors)")
        }
    }
}
