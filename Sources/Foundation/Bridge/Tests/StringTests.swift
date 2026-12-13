// SPDX-License-Identifier: Apache-2.0

// Tests of the string classes on the Nashi target (Sources/Foundation/String and
// Sources/Foundation/Bridge/NSString.m) beside the probes of Foundation/NSString, which judge
// everything the oracle recorded: the members at inputs it did not record, against a plain
// model of each rule or the standard library, the agreement of the members with one another,
// and the calls that end the process. They lie in this target because it is the one of
// Foundation that the package holds; they share its one build of the modules
// (FrameworkBuild.swift).

import Foundation
import XCTest

/// The program `Strings`, built with the model of the hash it names, which lies under ThirdParty/.
private func stringProgram() throws -> URL {
    try FrameworkBuild.made().program("Strings", in: repository.appendingPathComponent("Sources/Foundation/String/Tests/Programs"),
                                      with: [repository.appendingPathComponent("ThirdParty/swift-corelibs-foundation/Tests/Strings/StringHashModel.swift")])
}

final class StringTests: XCTestCase {
    /// The objects of the cluster, the encodings, searching and replacing, comparing, case,
    /// numeric values, paths, composed character sequences and character sets.
    func testMembersAgreeWithTheirRulesAndWithOneAnother() throws {
        try expectChecks(7831, of: try stringProgram())
    }

    func testUnsupportedStringRegexOptionsAreUnimplemented() throws {
        let program = try stringProgram()
        try expectUnimplemented("StringProtocol.range(of:options:range:locale:)", of: program, reaching: "string-regex-literal")
        for argument in ["string-regex-width", "string-regex-backwards"] {
            try expectUnimplemented("StringProtocol.replacingOccurrences(of:with:options:range:)", of: program, reaching: argument)
        }
    }

    /// A call the documentation answers with an exception, and an encoding that is none of
    /// the constants, is unimplemented and says so.
    func testWhatNeedsAnExceptionOrAnotherEncodingIsUnimplemented() throws {
        let program = try stringProgram()
        for (argument, api) in [("substring-range", "NSString.substring(with:)"), ("substring-from", "NSString.substring(from:)"), ("substring-to", "NSString.substring(to:)"),
                                ("compare-range", "NSString.compare(_:options:range:)"), ("find-range", "NSString.range(of:options:range:)"),
                                ("set-range", "NSString.rangeOfCharacter(from:options:range:)"), ("replace-range", "NSString.replacingOccurrences(of:with:options:range:)"),
                                ("replace-characters-range", "NSString.replacingCharacters(in:with:)"),
                                ("sequences-range", "NSString.rangeOfComposedCharacterSequences(for:)"),
                                ("long-index", "NSString.character(at:)"), ("long-characters", "NSString.getCharacters(_:range:)"),
                                ("immutable-append", "NSMutableString.replaceCharacters(in:with:)"), ("immutable-delete", "NSMutableString.deleteCharacters(in:)"),
                                ("mutable-insert", "NSMutableString.insert(_:at:)"), ("mutable-delete", "NSMutableString.deleteCharacters(in:)"),
                                ("mutable-replace", "NSMutableString.replaceCharacters(in:with:)"),
                                ("mutable-occurrences", "NSMutableString.replaceOccurrences(of:with:options:range:)"),
                                ("regex-find", "NSString.CompareOptions.regularExpression"), ("regex-replace", "NSString.CompareOptions.regularExpression"),
                                ("regex-compare", "NSString.CompareOptions.regularExpression"), ("regex-mutable", "NSString.CompareOptions.regularExpression"),
                                ("encoding-data", "NSString.data(using:allowLossyConversion:)"), ("encoding-init", "NSString.init(data:encoding:)"),
                                ("encoding-length", "NSString.lengthOfBytes(using:)"), ("encoding-maximum", "NSString.maximumLengthOfBytes(using:)"),
                                ("encoding-convert", "NSString.canBeConverted(to:)"), ("encoding-cstring", "NSString.cString(using:)")] {
            try expectUnimplemented(api, of: program, reaching: argument)
        }
        let ended = try execute([program.path, "nothing"])
        XCTAssertEqual(ended.output, "returned from nothing\n")
        XCTAssertEqual(ended.status, 0)
    }

    /// An index that is not less than the length ends the process in the call, as the oracle
    /// saw for an immutable string (docs/spec/Foundation/NSString.md, "Ended the process").
    func testAnIndexBeyondTheTextEndsTheProcess() throws {
        let program = try stringProgram()
        for argument in ["sequence-index", "sequence-index-long", "sequence-index-negative", "sequence-index-mutable"] {
            let ended = try execute([program.path, argument])
            XCTAssertTrue(ended.signalled, "\(argument): status \(ended.status)")
            XCTAssertEqual(ended.output, "", argument)
            XCTAssertTrue(ended.errors.contains("Fatal error: NSString.rangeOfComposedCharacterSequence(at:): the index must be less than the length"), "\(argument): \(ended.errors)")
            XCTAssertFalse(ended.errors.contains("unimplemented API"), "\(argument): \(ended.errors)")
        }
    }
}
