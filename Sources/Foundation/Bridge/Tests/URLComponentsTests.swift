// SPDX-License-Identifier: Apache-2.0

// Tests of NSURLComponents, NSURLQueryItem and the conversions of URLComponents and URLQueryItem
// on the Nashi target (Sources/Foundation/URLComponents), beside the probes of
// Foundation/URLComponents. These also cover target behavior beyond the oracle observations
// (memo N9 and N10) and the call that ends the process. They share one build (FrameworkBuild.swift).

import Foundation
import XCTest

private let urlComponentsPrograms = repository.appendingPathComponent("Sources/Foundation/URLComponents/Tests/Programs")

final class URLComponentsTests: XCTestCase {
    /// A value through its object and back, the copy, a program's own subclass, and items.
    func testConversionsCopiesAndSubclasses() throws {
        try expectChecks(59, of: try FrameworkBuild.made().program("URLComponents", in: urlComponentsPrograms))
    }

    func testPortRejectsNegativeIntegerConversions() throws {
        let program = try FrameworkBuild.made().program("URLComponents", in: urlComponentsPrograms)
        for argument in ["negative-port", "negative-infinity-port", "unsigned-overflow-port"] {
            let ended = try execute([program.path, argument], seconds: 120)
            XCTAssertTrue(ended.signalled, "\(argument): status \(ended.status)")
            XCTAssertEqual(ended.output, "", argument)
            XCTAssertTrue(ended.errors.split(separator: "\n").contains {
                $0.hasSuffix("Fatal error: Attempting to set port with a negative number")
            }, "\(argument): \(ended.errors)")
        }
    }

    func testInvalidComponentAssignmentsEndTheProcess() throws {
        let program = try FrameworkBuild.made().program("URLComponents", in: urlComponentsPrograms)
        for (argument, member) in [("invalid-scheme", "scheme"), ("invalid-user", "percentEncodedUser"),
                                   ("invalid-host", "percentEncodedHost")] {
            let ended = try execute([program.path, argument], seconds: 120)
            XCTAssertTrue(ended.signalled, "\(argument): status \(ended.status)")
            XCTAssertEqual(ended.output, "", argument)
            XCTAssertTrue(ended.errors.split(separator: "\n").contains {
                $0.hasSuffix("Fatal error: Attempting to set \(member) with invalid characters")
            }, "\(argument): \(ended.errors)")
        }
    }

    func testQueryItemDescriptionIncludesAddressAndFields() throws {
        let program = try FrameworkBuild.made().program("URLComponents", in: urlComponentsPrograms)
        let ended = try execute([program.path, "item-description"], seconds: 120)
        XCTAssertTrue(ended.status == 0 && !ended.signalled, "status \(ended.status)")
        XCTAssertEqual(ended.output, "checks: 5\n")
        XCTAssertEqual(ended.errors, "")
    }

    /// Check the target's null reference representation. The oracle recorded the payload
    /// and casts (A33) but did not measure the direct AnyObject reference bits (N9).
    func testSubclassCopyIsANullReference() throws {
        let program = try FrameworkBuild.made().program("URLComponents", in: urlComponentsPrograms)
        let ended = try execute([program.path, "subclass-copy"], seconds: 120)
        XCTAssertTrue(ended.status == 0 && !ended.signalled, "status \(ended.status)")
        XCTAssertEqual(ended.output, "returned\n[true, false, false, true]\n[false, false, false, false, false]\n")
        XCTAssertEqual(ended.errors, "")
    }

    /// The default object and its bridge match docs/spec/Foundation/NSURL.md C8 and B9.
    func testURLObjectInitializerAndBridge() throws {
        let program = try FrameworkBuild.made().program("URLComponents", in: urlComponentsPrograms)
        let ended = try execute([program.path, "url-init"], seconds: 120)
        XCTAssertTrue(ended.status == 0 && !ended.signalled, "status \(ended.status)")
        XCTAssertEqual(ended.output, "checks: 6\n")
        XCTAssertEqual(ended.errors, "")
    }

    /// The conversion of an object of a program's own subclass is not implemented, by each of
    /// the three conversions and for a subclass with a designated initializer of its own.
    func testSubclassConversionIsUnimplemented() throws {
        let program = try FrameworkBuild.made().program("URLComponents", in: urlComponentsPrograms)
        try expectUnimplemented("URLComponents._unconditionallyBridgeFromObjectiveC", of: program, reaching: "subclass-convert")
        try expectUnimplemented("URLComponents._unconditionallyBridgeFromObjectiveC", of: program, reaching: "tagged-convert")
        try expectUnimplemented("URLComponents._forceBridgeFromObjectiveC", of: program, reaching: "subclass-force")
        try expectUnimplemented("URLComponents._conditionallyBridgeFromObjectiveC", of: program, reaching: "subclass-conditional")
    }

    /// The unconditional conversion of a nil NSURLQueryItem ends the process in that call.
    func testNilQueryItemEndsTheProcess() throws {
        let program = try FrameworkBuild.made().program("URLComponents", in: urlComponentsPrograms)
        let ended = try execute([program.path, "nil-item"], seconds: 120)
        XCTAssertTrue(ended.signalled, "status \(ended.status)")
        XCTAssertEqual(ended.output, "")
        XCTAssertTrue(ended.errors.contains("Fatal error: URLQueryItem._unconditionallyBridgeFromObjectiveC(_:): the object must not be nil"), ended.errors)
        XCTAssertFalse(ended.errors.contains("unimplemented API"), ended.errors)
    }
}
