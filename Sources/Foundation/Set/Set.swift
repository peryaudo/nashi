// SPDX-License-Identifier: Apache-2.0
// The members of NSSet that Swift alone has or that take Swift's closures
// (docs/spec/Foundation/NSSet.md): `init(set:)` taking an NSSet, block enumeration and the members
// passing a test, and the conformances of NSNull. `init(objects:)`, the array literal, the class as a
// Sequence, the mirror and NSSet's representation as AnyHashable are in
// ThirdParty/swift-overlay/Sources/Foundation/CollectionMembers.swift; the rest of the classes is
// NSSet.m and NSNull.m. `init(coder:)` and `encode(with:)` trap until
// the archivers are (Foundation/NSCoding); NSMutableSet and NSCountedSet inherit NSSet's.

import ObjectiveC
internal import NashiRuntime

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
    @objc(initWithCoder:)
    public convenience init?(coder: NSCoder) {
        nashiUnimplemented("NSSet.init(coder:)")
    }

    @objc(encodeWithCoder:)
    public func encode(with coder: NSCoder) {
        nashiUnimplemented("NSSet.encode(with:)")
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
    @objc(initWithCoder:)
    public convenience init?(coder: NSCoder) {
        nashiUnimplemented("NSNull.init(coder:)")
    }

    @objc(encodeWithCoder:)
    public func encode(with coder: NSCoder) {
        nashiUnimplemented("NSNull.encode(with:)")
    }
}
