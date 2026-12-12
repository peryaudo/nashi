// SPDX-License-Identifier: Apache-2.0

// Tests of NSData, NSMutableData and NSDate on the Nashi target (Sources/Foundation/Data and
// Sources/Foundation/Date) beside the probes of Foundation/ValueClasses: the members at inputs the
// oracle did not record, the file members, the selectors, the choices the spec memo names under
// "Not probed", and the calls that end the process. They lie in this target because it is the one
// of Foundation that the package holds; they share its one build of the modules
// (FrameworkBuild.swift).

import Foundation
import XCTest

private let dataPrograms = repository.appendingPathComponent("Sources/Foundation/Data/Tests/Programs")
private let datePrograms = repository.appendingPathComponent("Sources/Foundation/Date/Tests/Programs")

final class ValueClassesTests: XCTestCase {
    func testDataMembersAgreeWithModelsAndTheRecordedChoices() throws {
        try expectChecks(9642, of: try FrameworkBuild.made().program("DataObjects", in: dataPrograms))
    }

    func testDateMembersAgreeWithTheRecordedChoices() throws {
        try expectChecks(959, of: try FrameworkBuild.made().program("Dates", in: datePrograms))
    }

    /// Each call ends the process in that call, with a message that names the member, and is not
    /// an unimplemented member.
    private func expectEnds(_ program: URL, _ cases: [(String, String)], file: StaticString = #filePath, line: UInt = #line) throws {
        for (argument, message) in cases {
            let ended = try execute([program.path, argument], seconds: 120)
            XCTAssertTrue(ended.signalled, "\(argument): status \(ended.status)", file: file, line: line)
            XCTAssertEqual(ended.output, "", argument, file: file, line: line)
            XCTAssertTrue(ended.errors.contains("Fatal error: " + message + "\n"), "\(argument): \(ended.errors)", file: file, line: line)
        }
    }

    func testBrokenPreconditionsEndTheProcess() throws {
        func range(_ member: String, _ range: String) -> String {
            "NSRangeException: \(member): range {\(range)} exceeds data length 5"
        }
        let combined = ": .atomic and .withoutOverwriting cannot be combined"
        try expectEnds(try FrameworkBuild.made().program("DataObjects", in: dataPrograms), [
            ("subdata-past-end", range("NSData.subdata(with:)", "4, 2")), ("subdata-location-past-end", range("NSData.subdata(with:)", "6, 0")),
            ("subdata-overflow", range("NSData.subdata(with:)", "1, \(Int.max)")), ("subdata-negative", range("NSData.subdata(with:)", "-1, 2")),
            ("get-range-past-end", range("NSData.getBytes(_:range:)", "4, 2")), ("range-of-past-end", range("NSData.range(of:options:in:)", "4, 2")),
            ("subscript-at-end", "NSData.subscript(_:): the position 5 is outside the bytes, of which there are 5"),
            ("replace-location-past-end", range("NSMutableData.replaceBytes(in:withBytes:)", "6, 0")),
            ("replace-length-location-past-end", range("NSMutableData.replaceBytes(in:withBytes:length:)", "6, 0")),
            ("reset-location-past-end", range("NSMutableData.resetBytes(in:)", "6, 1")),
            ("capacity-negative", "NSMutableData.init(capacity:): the capacity is negative"),
            ("increase-negative", "NSMutableData.increaseLength(by:): the extra length is negative"),
            ("init-length-negative", "NSMutableData.init(length:): the length is negative"),
            ("set-length-negative", "NSMutableData.length: the length is negative"),
            ("atomic-without-overwriting", "NSData.write(toFile:options:)" + combined), ("url-atomic-without-overwriting", "NSData.write(to:options:)" + combined),
        ])
        let abstract = "NSDate.init(timeIntervalSinceReferenceDate:): a subclass must override it and end in init()"
        try expectEnds(try FrameworkBuild.made().program("Dates", in: datePrograms), [("subclass-forwards", abstract), ("subclass-forwards-1970", abstract)])
    }

    /// The coding members are declared and trap as unimplemented until the archivers are
    /// (Foundation/NSCoding); so does a locale that is none.
    func testUnimplementedMembersTrap() throws {
        let data = try FrameworkBuild.made().program("DataObjects", in: dataPrograms)
        try expectUnimplemented("NSData.init(coder:)", of: data, reaching: "init-coder")
        try expectUnimplemented("NSData.init(coder:)", of: data, reaching: "mutable-init-coder")
        try expectUnimplemented("NSData.encode(with:)", of: data, reaching: "encode-with")
        let dates = try FrameworkBuild.made().program("Dates", in: datePrograms)
        try expectUnimplemented("NSDate.init(coder:)", of: dates, reaching: "init-coder")
        try expectUnimplemented("NSDate.encode(with:)", of: dates, reaching: "encode-with")
        try expectUnimplemented("NSDate.description(with:)", of: dates, reaching: "description-dictionary")
    }
}
