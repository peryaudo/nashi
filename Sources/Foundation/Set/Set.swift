// SPDX-License-Identifier: Apache-2.0
// The members of NSSet that Swift alone has or that take Swift's closures
// (docs/spec/Foundation/NSSet.md): the initializers of [Ov] (`init(objects:)`, the array literal,
// `init(set:)` taking an NSSet), the class as a Sequence, the mirror, block enumeration and the
// members passing a test, NSSet's representation as AnyHashable, and the conformances of NSNull.
// The rest of the classes is NSSet.m and NSNull.m. `init(coder:)` and `encode(with:)` trap until
// the archivers are (Foundation/NSCoding); NSMutableSet and NSCountedSet inherit NSSet's.

import ObjectiveC
internal import NashiRuntime

extension NSSet {
    /// D13: the arguments as an array.
    public convenience init(objects elements: Any...) {
        self.init(array: elements)
    }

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

extension NSSet: ExpressibleByArrayLiteral {
    /// D13, K2: the elements as an array.
    public required convenience init(arrayLiteral elements: Any...) {
        self.init(array: elements)
    }
}

extension NSSet: Sequence {
    /// D26: fast enumeration of the set itself.
    public func makeIterator() -> NSFastEnumerationIterator {
        NSFastEnumerationIterator(self)
    }
}

extension NSSet: CustomReflectable {
    /// D34, T8: the mirror of the set as Set has it.
    public var customMirror: Mirror {
        Mirror(reflecting: self as Set<NSObject>)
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

/// D45, B11: an NSSet as AnyHashable is the set of its members as AnyHashable.
extension NSSet: _HasCustomAnyHashableRepresentation {
    public func _toCustomAnyHashable() -> AnyHashable? {
        AnyHashable(self as! Set<AnyHashable>)
    }
}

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
