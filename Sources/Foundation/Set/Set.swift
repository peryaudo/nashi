// SPDX-License-Identifier: Apache-2.0
// The members of NSSet that Swift alone has or that take Swift's closures
// (docs/spec/Foundation/NSSet.md): `init(set:)` taking an NSSet, block enumeration and the members
// passing a test, and the conformances of NSNull. `init(objects:)`, the array literal, the class as a
// Sequence, the mirror and NSSet's representation as AnyHashable are in
// ThirdParty/swift-overlay/Sources/Foundation/CollectionMembers.swift; the rest of the classes is
// NSSet.m and NSNull.m. CodingInitializers.m initializes the class clusters.

import ObjectiveC

extension NSSet {
    /// D11: the members of the other set as the objects they are, without a conversion through
    /// Set.
    @nonobjc
    public convenience init(set anSet: NSSet) {
        self.init(array: anSet.allObjects)
    }

    @nonobjc
    public var underestimatedCount: Int {
        count
    }
}

extension NSSet: NSSecureCoding {
    // docs/spec/Foundation/NSSet.md K11.
    public class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:)
    public func encode(with coder: NSCoder) {
        // NSSet.md R1-R5 and NSCoding.md Y16, Y18. Snapshot before calling the coder.
        if !coder.allowsKeyedCoding {
            // NSCoding.md Y18(d). Both the distinct count and multiplicities use I.
            let counted = self as? NSCountedSet
            let entries = allObjects.map { ($0, counted?.count(for: $0)) }
            var size = UInt32(entries.count)
            coder.encodeValue(ofObjCType: "I", at: &size)
            for (member, count) in entries {
                coder.encode(member)
                if let count {
                    var multiplicity = UInt32(count)
                    coder.encodeValue(ofObjCType: "I", at: &multiplicity)
                }
            }
        } else if let counted = self as? NSCountedSet {
            let entries = allObjects.map { ($0, counted.count(for: $0)) }
            coder.encode(Int64(entries.count), forKey: "NS.count")
            for (index, entry) in entries.enumerated() {
                coder.encode(entry.0, forKey: "NS.object\(index)")
                coder.encode(Int64(entry.1), forKey: "NS.count\(index)")
            }
        } else {
            NSArray(array: allObjects).encodeMembers(with: coder)
        }
    }
}

/// K3: the oracle's compiler refused NSSet, NSMutableSet and NSCountedSet where Sendable is
/// required, the conformance being unavailable.
@available(*, unavailable)
extension NSSet: @unchecked Sendable {}

extension NSSet {
    /// D24, D25: the Objective-C methods, which a subclass may override, given the closure as a
    /// block made here, so that a caller needs no Blocks runtime of its own.
    public func enumerateObjects(_ block: (Any, UnsafeMutablePointer<ObjCBool>) -> Void) {
        __enumerateObjects(block)
    }

    public func enumerateObjects(options opts: NSEnumerationOptions = [], using block: (Any, UnsafeMutablePointer<ObjCBool>) -> Void) {
        __enumerateObjects(options: opts, using: block)
    }

    public func objects(passingTest predicate: (Any, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Set<AnyHashable> {
        __objects(passingTest: predicate)
    }

    public func objects(options opts: NSEnumerationOptions = [], passingTest predicate: (Any, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Set<AnyHashable> {
        __objects(options: opts, passingTest: predicate)
    }
}

extension NSNull: NSSecureCoding, @unchecked Sendable {
    // docs/spec/Foundation/NSSet.md K11.
    public class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:)
    public func encode(with coder: NSCoder) {
        // docs/spec/Foundation/NSCoding.md [CL] records only a class reference
        // for NSNull. The archiver writes it after this call.
    }
}

// Insert one distinct member with its stored multiplicity, without expanding it into copies.
@_silgen_name("_NashiInsertCountedMember")
private func insertCountedMember(_ set: NSCountedSet, _ member: AnyObject, _ count: Int) -> Bool

@_cdecl("_NashiDecodeCountedSet")
internal func decodeCountedSet(_ coder: NSCoder, _ set: NSCountedSet) -> Bool {
    // Y18, Y19. Validate the archive's counters without expanding the set.
    let archive = coder as? NSKeyedUnarchiver
    func invalid(_ message: String) -> Bool {
        if let archive, archive.error == nil {
            archive.failWithError(codingError(localized: "*** -[NSCountedSet initWithCoder:]: " + message))
        }
        return false
    }

    let size = coder.decodeInt64(forKey: "NS.count")
    guard coder.error == nil else { return false }
    guard size >= 0 else {
        return invalid("cannot decode set with \(size) elements in this version")
    }
    // NSCoding.md Y19 (Not probed). Check the merged run as in NSSet.m's
    // objectsOf, without allocating a buffer of repeated references.
    let maxRun = Int(UInt.max / UInt(MemoryLayout<AnyObject>.stride))
    for index in 0..<size {
        let memberKey = "NS.object\(index)", countKey = "NS.count\(index)"
        guard coder.containsValue(forKey: memberKey), coder.containsValue(forKey: countKey),
              let object = decodeMember(coder, forKey: memberKey) else { return false }
        let count = coder.decodeInt64(forKey: countKey)
        guard coder.error == nil else { return false }
        guard count != 0 else { return invalid("decode failure at index \(index) -- itemCount zero") }
        let existing = set.count(for: object)
        guard archive != nil || existing == 0 else { return false }
        let (total, overflow) = existing.addingReportingOverflow(Int(count))
        guard count > 0, !overflow, archive == nil || total <= maxRun else {
            return invalid("cannot store \(count) instances of item '\(object)' in this version")
        }
        guard insertCountedMember(set, object as AnyObject, total) else { return false }
    }
    return true
}
