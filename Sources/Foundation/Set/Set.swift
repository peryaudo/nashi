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
        // NSSet.md R1-R5 and NSCoding.md [CL]. Snapshot before calling the coder.
        if let counted = self as? NSCountedSet {
            let entries = allObjects.map { ($0, counted.count(for: $0)) }
            coder.encode(entries.count, forKey: "NS.count")
            for (index, entry) in entries.enumerated() {
                coder.encode(entry.0, forKey: "NS.object\(index)")
                coder.encode(entry.1, forKey: "NS.count\(index)")
            }
        } else {
            NSArray(array: allObjects).encode(with: coder)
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
    let size = coder.decodeInteger(forKey: "NS.count")
    guard size >= 0, coder.error == nil else { return false }
    for index in 0..<size {
        guard let object = decodeMember(coder, forKey: "NS.object\(index)") else { return false }
        let count = coder.decodeInteger(forKey: "NS.count\(index)")
        guard count > 0, coder.error == nil, insertCountedMember(set, object as AnyObject, count) else { return false }
    }
    return true
}
