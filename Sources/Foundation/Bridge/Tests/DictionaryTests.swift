// SPDX-License-Identifier: Apache-2.0

// Tests of NSDictionary, NSMutableDictionary, NSEnumerator and the bridging of Dictionary on the
// Nashi target (Sources/Foundation/Dictionary), beside the probes of Foundation/NSDictionary,
// which the target is not judged by until the area is listed (ADR-0055): the program states the
// answers of the memo and of what the oracle recorded for the area, and what neither
// observes (a table under many changes, the members of the heads of the class cluster through a
// subclass). They lie in this target because it is the one of Foundation that the package holds;
// they share its one build of the modules (FrameworkBuild.swift).

import Foundation
import XCTest

private let dictionaryPrograms = repository.appendingPathComponent("Sources/Foundation/Dictionary/Tests/Programs")

final class DictionaryTests: XCTestCase {
    /// The order of the keys, creating, copying, looking up, changing, enumerating, sorting,
    /// equality, the descriptions, the bridging in both directions, the hash of a bridged
    /// String, the file attributes, and the Objective-C side.
    func testDictionariesAnswerAsTheOracleDoes() throws {
        try expectChecks(141, of: try FrameworkBuild.made().program("Dictionaries", in: dictionaryPrograms))
    }

    /// The members that wait for the property-list codec, the key-value coding of the root class
    /// and the exceptions the pages document are unimplemented and say so.
    func testWhatWaitsForAnotherAreaIsUnimplemented() throws {
        let program = try FrameworkBuild.made().program("Dictionaries", in: dictionaryPrograms)
        for (argument, api) in [("write-url", "NSDictionary.write(to:)"), ("write-url-atomically", "NSDictionary.write(to:atomically:)"),
                                ("write-file", "NSDictionary.write(toFile:atomically:)"), ("contents-url", "NSDictionary.init(contentsOf:)"),
                                ("contents-url-error", "NSDictionary.init(contentsOf:error:)"), ("contents-file", "NSDictionary.init(contentsOfFile:)"),
                                ("value-at", "NSObject.value(forKey:)"), ("enumerator", "NSEnumerator.nextObject()"),
                                ("capacity", "NSMutableDictionary.init(capacity:)"), ("objects-keys-lengths", "NSDictionary.init(objects:forKeys:)"),
                                ("shared-key-set", "NSMutableDictionary.init(sharedKeySet:)"), ("bare-count", "NSDictionary.count"),
                                ("bare-object", "NSDictionary.object(forKey:)"), ("bare-keys", "NSDictionary.keyEnumerator()"),
                                ("bare-set", "NSMutableDictionary.setObject(_:forKey:)"), ("bare-remove", "NSMutableDictionary.removeObject(forKey:)"),
                                ("file-size-object", "NSDictionary.fileSize()")] {
            try expectUnimplemented(api, of: program, reaching: argument)
        }
        let ended = try execute([program.path, "nothing"], seconds: 120)
        XCTAssertEqual(ended.output, "returned from nothing\n")
        XCTAssertEqual(ended.status, 0)
    }

    /// The declarations have the Swift types of the pages, and what the pages make impossible
    /// does not build.
    func testDeclarationsHaveTheDocumentedSwiftTypes() throws {
        let frameworks = try FrameworkBuild.made()
        let accepted = try frameworks.typeCheck("""
            import Foundation
            let d: NSDictionary = ["a": 1]
            let m: NSMutableDictionary = ["a": 1]
            let key: any NSCopying = "a" as NSString
            let read: Any? = d[key]
            m[key] = 2
            let any: Any? = d["a"]
            m["b"] = nil
            let keys: [Any] = d.allKeys
            let forObject: [Any] = d.allKeys(for: 1)
            let values: [Any] = d.allValues
            let value: Any? = d.value(forKey: "a")
            let objects: [Any] = d.objects(forKeys: ["a"], notFoundMarker: NSObject())
            let object: Any? = d.object(forKey: "a")
            let count: Int = d.count
            let equal: Bool = d.isEqual(to: ["a": 1])
            let enumerator: NSEnumerator = d.keyEnumerator()
            let valuesEnumerator: NSEnumerator = d.objectEnumerator()
            let next: Any? = enumerator.nextObject()
            let rest: [Any] = valuesEnumerator.allObjects
            d.enumerateKeysAndObjects({ (_: Any, _: Any, stop: UnsafeMutablePointer<ObjCBool>) in stop.pointee = true })
            d.enumerateKeysAndObjects(options: [.concurrent, .reverse], using: { _, _, _ in })
            let iterator: NSDictionary.Iterator = d.makeIterator()
            let pair: (key: Any, value: Any)? = iterator.next()
            let fast: NSFastEnumerationIterator = NSFastEnumerationIterator(d)
            let enumeratorIterator: NSFastEnumerationIterator = enumerator.makeIterator()
            let underestimated: Int = d.underestimatedCount
            let sorted: [Any] = d.keysSortedByValue(comparator: { _, _ in .orderedSame })
            let sortedWithOptions: [Any] = d.keysSortedByValue(options: [.stable, .concurrent], usingComparator: { _, _ in ComparisonResult.orderedAscending })
            let passing: Set<AnyHashable> = d.keysOfEntries(passingTest: { _, _, _ in true })
            let passingWithOptions: Set<AnyHashable> = d.keysOfEntries(options: .concurrent, passingTest: { _, _, _ in false })
            let text: String = d.description + d.descriptionInStringsFileFormat + d.description(withLocale: nil) + d.description(withLocale: nil, indent: 1)
            let mirror: Mirror = d.customMirror
            let size: UInt64 = d.fileSize()
            let type: String? = d.fileType()
            let date: Date? = d.fileModificationDate()
            let owner: NSNumber? = d.fileOwnerAccountID()
            let hidden: Bool = d.fileExtensionHidden()
            let permissions: Int = d.filePosixPermissions()
            let code: UInt32 = d.fileHFSTypeCode()
            let made = NSDictionary(objects: [1], forKeys: ["a" as NSString])
            let one = NSDictionary(object: 1, forKey: "a" as NSString)
            let copied = NSDictionary(dictionary: ["a": 1], copyItems: true)
            let fromObject = NSDictionary(dictionary: d)
            let fromSwift = NSDictionary(dictionary: ["a": 1])
            let set: Any = NSDictionary.sharedKeySet(forKeys: ["a" as NSString])
            let shared = NSMutableDictionary(sharedKeySet: set)
            let capacity = NSMutableDictionary(capacity: 4)
            m.setObject(1, forKey: "c" as NSString)
            m.setValue(nil, forKey: "c")
            m.addEntries(from: ["d": 4])
            m.setDictionary([:])
            m.removeObject(forKey: "a")
            m.removeObjects(forKeys: ["a"])
            m.removeAllObjects()
            let swift: [String: Int] = d as! [String: Int]
            let back: NSDictionary = swift as NSDictionary
            let options: (UInt, UInt) = (NSEnumerationOptions.reverse.rawValue, NSSortOptions(rawValue: 16).rawValue)
            let coding: any NSSecureCoding = d
            let copying: (any NSCopying, any NSMutableCopying, any NSFastEnumeration) = (d, d, d)
            for (_, _) in d {}
            for _ in enumerator {}
            _ = (read, any, keys, forObject, values, value, objects, object, count, equal, next, rest, pair, fast, enumeratorIterator, underestimated)
            _ = (sorted, sortedWithOptions, passing, passingWithOptions, text, mirror, size, type, date, owner, hidden, permissions, code)
            _ = (made, one, copied, fromObject, fromSwift, shared, capacity, back, options, coding, copying)

            """, name: "dictionary-accepted")
        XCTAssertEqual(accepted.status, 0, accepted.everything)
        for (label, line) in [("immutable-set", "let d = NSDictionary(); d[\"a\" as NSString as NSCopying] = 1"),
                              ("immutable-set-object", "NSDictionary().setObject(1, forKey: \"a\" as NSString)"),
                              ("enumerator-reset", "NSEnumerator().reset()")] {
            let ended = try frameworks.typeCheck("import Foundation\n\(line)\n", name: "dictionary-refused-\(label)")
            XCTAssertEqual(ended.status, 1, "\(line)\n\(ended.everything)")
            XCTAssertTrue(ended.errors.contains("error:"), "\(line)\n\(ended.errors)")
        }
    }
}
