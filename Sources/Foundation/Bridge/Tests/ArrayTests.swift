// SPDX-License-Identifier: Apache-2.0

// Tests of NSArray and NSMutableArray on the Nashi target (Sources/Foundation/Array), beside the
// probes of Foundation/NSArray, which the target is not judged by until the area is listed
// (ADR-0055): the program states the answers the oracle recorded for the probes it names, and
// what they do not observe (the members of NSArray through a subclass that overrides only the
// primitive members). They lie in this target because it is the one of Foundation that the
// package holds; they share its one build of the modules (FrameworkBuild.swift).

import Foundation
import XCTest

private let arrayPrograms = repository.appendingPathComponent("Sources/Foundation/Array/Tests/Programs")

final class ArrayTests: XCTestCase {
    /// Creating, reading, finding, enumerating, equality and copying, deriving, sorting, the
    /// descriptions, the path filter, changing a mutable array, the bridging, and the
    /// Objective-C side.
    func testArraysAnswerAsTheOracleDoes() throws {
        try expectChecks(72, of: try FrameworkBuild.made().program("Arrays", in: arrayPrograms))
    }

    /// The file members wait for the property-list codec, the oracle recorded no text of
    /// debugDescription, the root class's key-value coding is Foundation/KVC's, and the preconditions the
    /// memo states under "Ended the process" end the process with the member's name.
    func testWhatWaitsOrEndsTheProcessIsUnimplemented() throws {
        let program = try FrameworkBuild.made().program("Arrays", in: arrayPrograms)
        for (argument, api) in [("write-url", "NSArray.write(to:)"), ("write-url-atomically", "NSArray.write(to:atomically:)"),
                                ("write-file", "NSArray.write(toFile:atomically:)"), ("contents-url", "NSArray.init(contentsOf:)"),
                                ("contents-url-error", "NSArray.init(contentsOf:error:)"), ("contents-file", "NSArray.init(contentsOfFile:)"),
                                ("debug-description", "NSArray.debugDescription"), ("value-for-key", "NSObject.value(forKey:)"),
                                ("index-at-count", "NSArray.object(at:)"), ("capacity-negative", "NSMutableArray.init(capacity:)"),
                                ("enumerate-beyond", "NSArray.enumerateObjects(at:options:using:)"),
                                ("insert-mismatch", "NSMutableArray.insert(_:at:)"), ("remove-beyond", "NSMutableArray.removeObjects(at:)"),
                                ("replace-mismatch", "NSMutableArray.replaceObjects(at:with:)"),
                                ("exchange-at-count", "NSMutableArray.exchangeObject(at:withObjectAt:)"),
                                ("paths-number", "NSArray.pathsMatchingExtensions(_:)"),
                                ("add-while-enumerating", "NSFastEnumerationIterator.next()"),
                                ("remove-while-enumerating", "NSFastEnumerationIterator.next()")] {
            try expectUnimplemented(api, of: program, reaching: argument)
        }
        let ended = try execute([program.path, "nothing"], seconds: 120)
        XCTAssertEqual(ended.output, "returned from nothing\n")
        XCTAssertEqual(ended.status, 0)
    }
}
