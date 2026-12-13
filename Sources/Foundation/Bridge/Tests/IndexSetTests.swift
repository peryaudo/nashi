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
        try expectChecks(4937, of: try FrameworkBuild.made().program("IndexSets", in: indexSetPrograms))
    }

    /// Exchange secure archives with the toolchain's Foundation (NSIndexSet.md [CL]).
    func testSecureArchivesInteroperateWithCorelibs() throws {
        let program = try FrameworkBuild.made().program("IndexSets", in: indexSetPrograms)
        let run = IndexSet(128..<257)
        let disjoint = run.union([0, 1, 16384, NSNotFound - 1])
        let cases = [NSIndexSet(), NSIndexSet(indexSet: run), NSIndexSet(indexSet: disjoint),
                     NSMutableIndexSet(indexSet: disjoint)]
        for original in cases {
            let archive = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
            let ended = try execute([program.path, "rearchive", archive.base64EncodedString()], seconds: 120)
            XCTAssertFalse(ended.signalled)
            XCTAssertEqual(ended.status, 0, ended.errors)
            XCTAssertEqual(ended.errors, "")
            let lines = ended.output.components(separatedBy: "\n")
            XCTAssertEqual(lines.count, 3)
            let expected = (original as IndexSet).rangeView.map { [$0.lowerBound, $0.count] }
            XCTAssertEqual(lines.first, String(describing: expected))
            XCTAssertEqual(lines.last, "")
            let text = try XCTUnwrap(lines.dropFirst().first)
            let data = try XCTUnwrap(Data(base64Encoded: text))
            let restored = try XCTUnwrap(NSKeyedUnarchiver.unarchivedObject(ofClass: NSIndexSet.self, from: data))
            XCTAssertTrue(type(of: restored) == type(of: original))
            XCTAssertEqual(restored as IndexSet, original as IndexSet)
        }
    }

    /// A call that breaks a precondition of "Ended the process" ends the process in that call,
    /// with a message that names the member, and is not an unimplemented member.
    func testBrokenPreconditionsEndTheProcess() throws {
        let program = try FrameworkBuild.made().program("IndexSets", in: indexSetPrograms)
        let range = ": the range must end at or below NSNotFound"
        let index = ": the index must be less than NSNotFound"
        let cases = [("init-index-notfound", "NSIndexSet.init(index:)" + index), ("mutable-init-index-notfound", "NSIndexSet.init(index:)" + index),
                     ("init-range-past-notfound", "NSIndexSet.init(indexesIn:)" + range), ("init-range-overflow", "NSIndexSet.init(indexesIn:)" + range),
                     ("decode-past-notfound", "NSIndexSet.init(coder:)" + range),
                     ("decode-packed-past-notfound", "NSIndexSet.init(coder:)" + range),
                     ("decode-negative-end", "NSIndexSet.init(coder:): the range must end at or above zero"),
                     ("decode-minimum-length", "NSIndexSet.init(coder:): the range must end at or above zero"),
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
