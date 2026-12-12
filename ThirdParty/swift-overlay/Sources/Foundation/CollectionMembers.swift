// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 2014 - 2017 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See https://swift.org/LICENSE.txt for license information
// See https://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// The members the overlay adds to NSArray, NSDictionary, NSMutableDictionary, NSSet, NSEnumerator and
// NSString: the literals and the variadic initializers, the subscripts with a key of type Any, the
// classes as Sequences, their mirrors, what each is inside AnyHashable, and the String of an
// NSString. Adapted from swiftlang/swift, tag swift-5.4-RELEASE, the extensions of these classes in
// `stdlib/public/Darwin/Foundation/NSArray.swift`,
// `stdlib/public/Darwin/Foundation/NSDictionary.swift`,
// `stdlib/public/Darwin/Foundation/NSSet.swift`,
// `stdlib/public/Darwin/Foundation/NSFastEnumeration.swift`,
// `stdlib/public/Darwin/Foundation/NSString.swift` and
// `stdlib/public/Darwin/Foundation/String.swift`. Changed by Nashi: the literal of a dictionary takes
// only keys that can be copied; its iterator holds the dictionary beside the iterator of the keys;
// and the String of an NSString is made by the conversion of Bridging.swift. The items named here are
// those of the memos docs/spec/Foundation/NSArray.md, NSDictionary.md and NSSet.md.

import ObjectiveC

extension NSArray: ExpressibleByArrayLiteral {
    /// D6: the listed elements, in their order.
    public required convenience init(arrayLiteral elements: Any...) {
        self.init(array: elements)
    }
}

extension NSArray {
    /// D12.
    public convenience init(objects elements: Any...) {
        self.init(array: elements)
    }
}

extension NSArray: Sequence {
    /// D36: the elements through fast enumeration.
    public final func makeIterator() -> NSFastEnumerationIterator {
        NSFastEnumerationIterator(self)
    }
}

extension NSArray: CustomReflectable {
    /// The mirror of the elements as an array of objects, a child per element with no label
    /// (T10).
    public var customMirror: Mirror {
        Mirror(reflecting: self as [AnyObject])
    }
}

extension NSArray: _HasCustomAnyHashableRepresentation {
    /// The Array of the elements as AnyHashable, as NSString is its String; an array put in a Swift
    /// Set or used as a key comes back as an NSArray of the bridged elements (C7 of
    /// docs/spec/Foundation/NSSet.md).
    @nonobjc
    public func _toCustomAnyHashable() -> AnyHashable? {
        AnyHashable(self as! [AnyHashable])
    }
}

extension NSDictionary: ExpressibleByDictionaryLiteral {
    /// D12: the pairs in their order, key first; the keys must be copyable objects.
    public required convenience init(dictionaryLiteral elements: (Any, Any)...) {
        self.init(objects: elements.map { $0.1 }, forKeys: elements.map { $0.0 as AnyObject as! NSCopying })
    }
}

extension NSDictionary {
    /// D15: nil for a key the dictionary does not hold, whatever its type.
    @objc
    public dynamic subscript(key: Any) -> Any? {
        @objc(__swift_objectForKeyedSubscript:)
        get {
            object(forKey: key)
        }
    }
}

extension NSMutableDictionary {
    /// D33: setting nil removes the entry; the key must be a copyable object.
    @objc
    public override dynamic subscript(key: Any) -> Any? {
        @objc(__swift_objectForKeyedSubscript:)
        get {
            object(forKey: key)
        }
        @objc(__swift_setObject:forKeyedSubscript:)
        set {
            let copyable = key as AnyObject as! NSCopying
            if let newValue {
                setObject(newValue, forKey: copyable)
            } else {
                removeObject(forKey: copyable)
            }
        }
    }
}

extension NSDictionary: Sequence {
    /// D22: the entries, each as its key and the value the dictionary has for it when it is
    /// reached.
    public final class Iterator: IteratorProtocol {
        private var keys: NSFastEnumerationIterator
        private let dictionary: NSDictionary

        internal init(_ dictionary: NSDictionary) {
            self.dictionary = dictionary
            keys = NSFastEnumerationIterator(dictionary)
        }

        public final func next() -> (key: Any, value: Any)? {
            guard let key = keys.next() else {
                return nil
            }
            return (key: key, value: dictionary.object(forKey: key)!)
        }
    }

    public func makeIterator() -> Iterator {
        Iterator(self)
    }
}

extension NSDictionary: CustomReflectable {
    /// The mirror of the dictionary as Dictionary has it: a child per entry, with no label.
    public var customMirror: Mirror {
        Mirror(reflecting: self as [NSObject: AnyObject])
    }
}

extension NSDictionary: _HasCustomAnyHashableRepresentation {
    /// The Dictionary of the entries as AnyHashable, as NSArray is its Array; a dictionary put in a
    /// Swift Set comes back as the Dictionary of the bridged entries (B14 of
    /// docs/spec/Foundation/NSSet.md).
    @nonobjc
    public func _toCustomAnyHashable() -> AnyHashable? {
        AnyHashable(self as! [AnyHashable: AnyHashable])
    }
}

extension NSEnumerator: Sequence {
    public func makeIterator() -> NSFastEnumerationIterator {
        NSFastEnumerationIterator(self)
    }
}

extension NSSet: ExpressibleByArrayLiteral {
    /// D13, K2: the elements as an array.
    public required convenience init(arrayLiteral elements: Any...) {
        self.init(array: elements)
    }
}

extension NSSet {
    /// D13: the arguments as an array.
    public convenience init(objects elements: Any...) {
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

/// D45, B11: an NSSet as AnyHashable is the set of its members as AnyHashable.
extension NSSet: _HasCustomAnyHashableRepresentation {
    public func _toCustomAnyHashable() -> AnyHashable? {
        AnyHashable(self as! Set<AnyHashable>)
    }
}

extension NSString: _HasCustomAnyHashableRepresentation {
    /// The String of the same value, so that a string object and the String are one key.
    @nonobjc
    public func _toCustomAnyHashable() -> AnyHashable? {
        AnyHashable(String._unconditionallyBridgeFromObjectiveC(self))
    }
}

extension String {
    public init(_ cocoaString: NSString) {
        self = String._unconditionallyBridgeFromObjectiveC(cocoaString)
    }
}
