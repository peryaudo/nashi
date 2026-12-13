// SPDX-License-Identifier: Apache-2.0

// Tests of NSIndexSet, NSMutableIndexSet and the bridge of IndexSet on the Nashi target
// (Sources/Foundation/IndexSets) beside the probes of Foundation/NSIndexSet and
// Foundation/IndexSet, which judge everything the oracle recorded: the members at inputs it did
// not record, against a plain model, the selectors, the choices the spec memo names under "Not
// probed", and the calls that end the process. They lie in this target because it is the one
// of Foundation that the package holds; they share its one build of the modules
// (FrameworkBuild.swift).

import Foundation
import XCTest

private let indexSetPrograms = repository.appendingPathComponent("Sources/Foundation/IndexSets/Tests/Programs")

final class IndexSetTests: XCTestCase {
    /// The members against a model of random sets, the unobserved choices, the selectors and
    /// the reference type.
    func testMembersAgreeWithAModelAndTheRecordedChoices() throws {
        try expectChecks(4868, of: try FrameworkBuild.made().program("IndexSets", in: indexSetPrograms))
    }

    /// A call that breaks a precondition of "Ended the process" ends the process in that call,
    /// with a message that names the member, and is not an unimplemented member.
    func testBrokenPreconditionsEndTheProcess() throws {
        let program = try FrameworkBuild.made().program("IndexSets", in: indexSetPrograms)
        let range = ": the range must end at or below NSNotFound"
        let index = ": the index must be less than NSNotFound"
        let cases = [("init-index-notfound", "NSIndexSet.init(index:)" + index), ("mutable-init-index-notfound", "NSIndexSet.init(index:)" + index),
                     ("init-range-past-notfound", "NSIndexSet.init(indexesIn:)" + range), ("init-range-overflow", "NSIndexSet.init(indexesIn:)" + range),
                     ("add-notfound", "NSMutableIndexSet.add(_:)" + index), ("add-in-past-notfound", "NSMutableIndexSet.add(in:)" + range),
                     ("shift-to-notfound", "NSMutableIndexSet.shiftIndexesStarting(at:by:): no index may be moved to NSNotFound or past it"),
                     ("shift-past-notfound", "NSMutableIndexSet.shiftIndexesStarting(at:by:): no index may be moved to NSNotFound or past it"),
                     ("indexset-insert-ending-below-zero", "IndexSet.insert(integersIn:): a non-empty range must end at 0 or above"),
                     ("indexset-decode-ending-below-zero", "IndexSet.insert(integersIn:): a non-empty range must end at 0 or above"),
                     ("indexset-insert-length-overflow", "IndexSet.insert(integersIn:): the length of the range must fit in Int")]
        for (argument, message) in cases {
            let ended = try execute([program.path, argument], seconds: 120)
            XCTAssertTrue(ended.signalled, "\(argument): status \(ended.status)")
            XCTAssertEqual(ended.output, "", argument)
            XCTAssertTrue(ended.errors.contains("Fatal error: " + message), "\(argument): \(ended.errors)")
            XCTAssertFalse(ended.errors.contains("unimplemented API"), "\(argument): \(ended.errors)")
        }
    }

    /// Even the empty set needs the coder's primitives. A bare NSCoder has none (NSCoding D5).
    func testCodingMembersReachAbstractCoderPrimitives() throws {
        let program = try FrameworkBuild.made().program("IndexSets", in: indexSetPrograms)
        let cases = [("init-coder", "decodeValue(ofObjCType:at:)"), ("mutable-init-coder", "decodeValue(ofObjCType:at:)"),
                     ("encode-with", "encodeValue(ofObjCType:at:)")]
        for (argument, api) in cases {
            let ended = try execute([program.path, argument], seconds: 120)
            XCTAssertTrue(ended.signalled, "\(argument): status \(ended.status)")
            XCTAssertEqual(ended.output, "", argument)
            XCTAssertTrue(ended.errors.contains("Fatal error: NSCoder.\(api) must be overridden by a concrete coder"), "\(argument): \(ended.errors)")
            XCTAssertFalse(ended.errors.contains("unimplemented API"), argument)
        }
    }
}
