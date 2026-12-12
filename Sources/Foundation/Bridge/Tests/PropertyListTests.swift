// SPDX-License-Identifier: Apache-2.0

// Tests of PropertyListSerialization on the Nashi target (Sources/Foundation/PropertyList and the codec
// in ThirdParty/swift-corelibs-foundation), beside the probes of Foundation/PropertyList, which the
// target is not judged by until the area is listed (ADR-0055). They lie in this target because it is
// the one of Foundation that the package holds; they share its one build of the modules
// (FrameworkBuild.swift). The members of NSArray and NSDictionary that read and write files are tested
// in ArrayTests.swift and DictionaryTests.swift.

import Foundation
import XCTest

private let propertyListPrograms = repository.appendingPathComponent("Sources/Foundation/PropertyList/Tests/Programs")

final class PropertyListTests: XCTestCase {
    /// What is a property list, the bytes of both formats that are written, the three formats that
    /// are read with their options, encodings and errors, the obsolete members, and damaged data.
    func testPropertyListsAnswerAsTheOracleDoes() throws {
        try expectChecks(208, of: try FrameworkBuild.made().program("PropertyLists", in: propertyListPrograms))
    }

    /// Text in an encoding that is known by its name and that nothing on the target converts ends the
    /// process with the member's name.
    func testAnEncodingThatIsNotConvertedIsUnimplemented() throws {
        let program = try FrameworkBuild.made().program("PropertyLists", in: propertyListPrograms)
        for argument in ["shift-jis", "code-page", "latin2"] {
            try expectUnimplemented("PropertyListSerialization.propertyList(from:options:format:)", of: program, reaching: argument)
        }
        let ended = try execute([program.path, "nothing"], seconds: 120)
        XCTAssertEqual(ended.output, "returned from nothing\n")
        XCTAssertEqual(ended.status, 0)
    }
}
