// SPDX-License-Identifier: Apache-2.0

// Tests of NSSet, NSMutableSet, NSCountedSet, NSNull and the bridging of Set on the Nashi target
// (Sources/Foundation/Set), beside the probes of Foundation/NSSet, which the target is not judged
// by until the area is listed (ADR-0055): the program states the answers of the memo and of what
// the oracle recorded for the area, and what neither observes (a table under many changes, the
// members of the heads of the class cluster through a subclass). They lie in this target because
// it is the one of Foundation that the package holds; they share its one build of the modules
// (FrameworkBuild.swift).

import Foundation
import XCTest

private let setPrograms = repository.appendingPathComponent("Sources/Foundation/Set/Tests/Programs")

final class SetTests: XCTestCase {
    /// The order of the members, creating, membership, enumerating, equality and copies, deriving,
    /// the descriptions, the key-value members, changing, counting, the bridging in both
    /// directions, the null object, and the Objective-C side.
    func testSetsAnswerAsTheOracleDoes() throws {
        try expectChecks(247, of: try FrameworkBuild.made().program("Sets", in: setPrograms))
    }

    /// The primitive members no subclass overrides, a negative capacity, a nil member and the
    /// key-value coding of the root class are unimplemented and say so.
    func testWhatWaitsForAnotherAreaIsUnimplemented() throws {
        let program = try FrameworkBuild.made().program("Sets", in: setPrograms)
        for (argument, api) in [("bare-count", "NSSet.count"), ("bare-member", "NSSet.member(_:)"), ("bare-enumerator", "NSSet.objectEnumerator()"),
                                ("bare-init", "NSSet.init(objects:count:)"), ("bare-add", "NSMutableSet.add(_:)"), ("bare-remove", "NSMutableSet.remove(_:)"),
                                ("capacity", "NSMutableSet.init(capacity:)"), ("counted-capacity", "NSCountedSet.init(capacity:)"),
                                ("nil-member", "NSSet.init(objects:count:)"), ("value-at", "NSObject.value(forKey:)"),
                                ("value-of-string", "NSObject.value(forKey:)"), ("set-value-of-string", "NSObject.setValue(_:forKey:)")] {
            try expectUnimplemented(api, of: program, reaching: argument)
        }
        let ended = try execute([program.path, "nothing"], seconds: 120)
        XCTAssertEqual(ended.output, "returned from nothing\n")
        XCTAssertEqual(ended.status, 0)
    }

    func testCodingMembersUsePrimitivesOnlyForStoredState() throws {
        let program = try FrameworkBuild.made().program("Sets", in: setPrograms)
        for argument in ["init-coder", "mutable-init-coder"] {
            try expectAbstractCoder("containsValue(forKey:)", of: program, reaching: argument)
        }
        try expectAbstractCoder("decodeInt64(forKey:)", of: program, reaching: "counted-init-coder")
        try expectAbstractCoder("encode(_:forKey:)", of: program, reaching: "encode-with")
        for argument in ["null-init-coder", "null-encode-with"] {
            let ended = try execute([program.path, argument], seconds: 120)
            XCTAssertEqual(ended.status, 0)
            XCTAssertEqual(ended.output, "returned from \(argument)\n")
            XCTAssertEqual(ended.errors, "")
        }
    }

    /// The declarations have the Swift types of the pages, and what the pages make impossible
    /// does not build.
    func testDeclarationsHaveTheDocumentedSwiftTypes() throws {
        let frameworks = try FrameworkBuild.made()
        let accepted = try frameworks.typeCheck("""
            import Foundation
            let s: NSSet = ["a", 1, 2.5]
            let m: NSMutableSet = ["a"]
            let c: NSCountedSet = ["a", "a"]
            let objects: [AnyObject] = ["a" as NSString]
            let designated: (UnsafePointer<AnyObject>?, Int) -> NSSet = NSSet.init(objects:count:)
            let convenience: (UnsafePointer<AnyObject>, Int) -> NSSet = { NSSet(objects: $0, count: $1) }
            let mutableMade: (UnsafePointer<AnyObject>, Int) -> NSMutableSet = { NSMutableSet(objects: $0, count: $1) }
            let made = (NSSet(), NSSet(object: 1), NSSet(objects: 1, 2), NSSet(array: [1]), NSSet(set: ["a"]), NSSet(set: s), NSSet(set: ["a"], copyItems: true))
            let mutables = (NSMutableSet(), NSMutableSet(capacity: 2), NSCountedSet(capacity: 2), NSCountedSet(array: [1]), NSCountedSet(set: ["a"]), NSCountedSet())
            let count: Int = s.count
            let all: [Any] = s.allObjects
            let any: Any? = s.anyObject()
            let contained: Bool = s.contains("a") && s.contains(where: { _ in true })
            let member: Any? = s.member("a")
            let enumerator: NSEnumerator = s.objectEnumerator()
            s.enumerateObjects({ (_: Any, stop: UnsafeMutablePointer<ObjCBool>) in stop.pointee = true })
            s.enumerateObjects(options: [.concurrent, .reverse], using: { _, _ in })
            s.enumerateObjects(using: { _, _ in })
            let passing: Set<AnyHashable> = s.objects(passingTest: { _, _ in true })
            let passingWithOptions: Set<AnyHashable> = s.objects(options: .concurrent, passingTest: { _, _ in false })
            let compared: (Bool, Bool, Bool) = (s.isSubset(of: ["a"]), s.intersects(["a"]), s.isEqual(to: ["a"]))
            let derived: (Set<AnyHashable>, Set<AnyHashable>, Set<AnyHashable>) = (s.adding("b"), s.addingObjects(from: ["c"] as Set<AnyHashable>), s.addingObjects(from: ["d"] as [Any]))
            let value: Any = s.value(forKey: "k")
            s.setValue(nil, forKey: "k")
            let text: String = s.description + s.description(withLocale: nil)
            let iterator: NSFastEnumerationIterator = s.makeIterator()
            let underestimated: Int = s.underestimatedCount
            let mirror: Mirror = s.customMirror
            m.add("b")
            m.addObjects(from: ["c"])
            m.remove("a")
            m.union(["d"])
            m.minus(["d"])
            m.intersect(["b"])
            m.setSet(["e"])
            m.removeAllObjects()
            c.add("a")
            c.remove("a")
            let counter: Int = c.count(for: "a")
            let countedEnumerator: NSEnumerator = c.objectEnumerator()
            let swift: Set<String> = s as! Set<String>
            let back: NSSet = swift as NSSet
            let hashable: AnyHashable = AnyHashable(s)
            let null: NSNull = NSNull()
            let sendable: any Sendable = null
            let coding: (any NSSecureCoding, any NSSecureCoding) = (s, null)
            let copying: (any NSCopying, any NSMutableCopying, any NSFastEnumeration, any NSCopying) = (s, s, s, null)
            for _ in s {}
            _ = (objects, designated, convenience, mutableMade, made, mutables, count, all, any, contained, member, enumerator, passing, passingWithOptions)
            _ = (compared, derived, value, text, iterator, underestimated, mirror, counter, countedEnumerator, back, hashable, sendable, coding, copying)

            """, name: "set-accepted")
        XCTAssertEqual(accepted.status, 0, accepted.everything)
        for (label, line) in [("immutable-add", "NSSet().add(\"a\")"),
                              ("null-class-method", "_ = NSNull.null()"),
                              ("union-plain", "let s = NSSet(); NSMutableSet().union(s)"),
                              ("counted-plain", "let c: NSCountedSet = NSSet()")] {
            let ended = try frameworks.typeCheck("import Foundation\n\(line)\n", name: "set-refused-\(label)")
            XCTAssertEqual(ended.status, 1, "\(line)\n\(ended.everything)")
            XCTAssertTrue(ended.errors.contains("error:"), "\(line)\n\(ended.errors)")
        }
        // K3: the conformance to Sendable is unavailable for the three set classes, the two
        // subclasses inheriting it from NSSet, which the compiler names (an error in the Swift 6
        // language mode).
        for type in ["NSSet", "NSMutableSet", "NSCountedSet"] {
            let ended = try frameworks.typeCheck("import Foundation\nlet s: any Sendable = \(type)()\n_ = s\n", name: "set-sendable-\(type)")
            XCTAssertTrue(ended.errors.contains("conformance of 'NSSet' to 'Sendable' is unavailable"), "\(type)\n\(ended.errors)")
        }
    }
}
