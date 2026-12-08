// SPDX-License-Identifier: Apache-2.0

// Tests of NSURLComponents, NSURLQueryItem and the conversions of URLComponents and URLQueryItem
// on the Nashi target (Sources/Foundation/URLComponents), beside the probes of
// Foundation/URLComponents: what the spec memo names as unobserved (N6 to N7) and the call that
// ends the process. They share the one build of the modules (FrameworkBuild.swift).

import Foundation
import XCTest

private let urlComponentsPrograms = repository.appendingPathComponent("Sources/Foundation/URLComponents/Tests/Programs")

final class URLComponentsTests: XCTestCase {
    /// A value through its object and back, the copy, a program's own subclass, and items.
    func testConversionsCopiesAndSubclasses() throws {
        try expectChecks(27, of: try FrameworkBuild.made().program("URLComponents", in: urlComponentsPrograms))
    }

    /// The copy of an object of a program's own subclass is not implemented.
    func testSubclassCopyIsUnimplemented() throws {
        let program = try FrameworkBuild.made().program("URLComponents", in: urlComponentsPrograms)
        try expectUnimplemented("NSURLComponents.copy(with:)", of: program, reaching: "subclass-copy")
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
