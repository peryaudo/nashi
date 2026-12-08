// SPDX-License-Identifier: Apache-2.0
// The members of NSDictionary and NSMutableDictionary that Swift alone has or that take Swift's
// types (docs/spec/Foundation/NSDictionary.md): the dictionary literal, the initializer from an
// NSDictionary, the subscripts with a key of type Any, the class as a Sequence of its entries,
// the mirror, block enumeration, sorting by a comparator, the keys of the entries that pass a
// test, and the file-attribute accessors with the bridging of their keys. The rest of the two
// classes is NSDictionary.m. Writing to and reading from a property list waits for
// Foundation/PropertyList, and `init(coder:)` and `encode(with:)` wait for NSCoder, which the
// target does not declare yet.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

extension NSDictionary: ExpressibleByDictionaryLiteral {
    /// D12: the pairs in their order, key first; the keys must be copyable objects.
    public required convenience init(dictionaryLiteral elements: (Any, Any)...) {
        self.init(objects: elements.map { $0.1 }, forKeys: elements.map { $0.0 as AnyObject as! NSCopying })
    }
}

extension NSDictionary {
    /// D10: the keys and values of the other dictionary as the objects they are, without a
    /// conversion through Dictionary.
    @objc(__swiftInitWithDictionary_NSDictionary:)
    public dynamic convenience init(dictionary otherDictionary: NSDictionary) {
        var keys: [any NSCopying] = []
        var values: [Any] = []
        for (key, value) in otherDictionary {
            keys.append(key as AnyObject as! NSCopying)
            values.append(value)
        }
        self.init(objects: values, forKeys: keys)
    }

    /// D15: nil for a key the dictionary does not hold, whatever its type.
    @objc
    public dynamic subscript(key: Any) -> Any? {
        @objc(__swift_objectForKeyedSubscript:)
        get {
            object(forKey: key)
        }
    }

    @nonobjc
    public var underestimatedCount: Int {
        count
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

extension NSDictionary: NSSecureCoding {}

extension NSDictionary: _HasCustomAnyHashableRepresentation {
    /// The Dictionary of the entries as AnyHashable, as NSArray is its Array
    /// (stdlib/public/Darwin/Foundation/NSDictionary.swift of swiftlang/swift, release 5.4); a
    /// dictionary put in a Swift Set comes back as the Dictionary of the bridged entries
    /// (B14 of docs/spec/Foundation/NSSet.md).
    @nonobjc
    public func _toCustomAnyHashable() -> AnyHashable? {
        AnyHashable(self as! [AnyHashable: AnyHashable])
    }
}

extension NSDictionary {
    /// D19 to D21: the Objective-C methods, which a subclass may override, given the closure as
    /// a block made here, so that a caller needs no Blocks runtime of its own.
    public func enumerateKeysAndObjects(_ block: (Any, Any, UnsafeMutablePointer<ObjCBool>) -> Void) {
        __enumerateKeysAndObjects(block)
    }

    public func enumerateKeysAndObjects(options opts: NSEnumerationOptions = [], using block: (Any, Any, UnsafeMutablePointer<ObjCBool>) -> Void) {
        __enumerateKeysAndObjects(options: opts, using: block)
    }

    /// D25, D26: the keys in the order of their values, values that compare the same in the
    /// dictionary's order whatever the options ask (S2).
    public func keysSortedByValue(comparator cmptr: (Any, Any) -> ComparisonResult) -> [Any] {
        keysSortedByValue(options: [], usingComparator: cmptr)
    }

    public func keysSortedByValue(options opts: NSSortOptions = [], usingComparator cmptr: (Any, Any) -> ComparisonResult) -> [Any] {
        Array(self).sorted { cmptr($0.value, $1.value) == .orderedAscending }.map(\.key)
    }

    /// D27: the keys of the entries for which the test answers true, until it sets the stop
    /// flag; as a set they are what the keys are as AnyHashable.
    public func keysOfEntries(passingTest predicate: (Any, Any, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Set<AnyHashable> {
        keysOfEntries(options: [], passingTest: predicate)
    }

    public func keysOfEntries(options opts: NSEnumerationOptions = [], passingTest predicate: (Any, Any, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Set<AnyHashable> {
        var keys = Set<AnyHashable>()
        enumerateKeysAndObjects(options: opts) { key, value, stop in
            if predicate(key, value, stop) {
                keys.insert(AnyHashable(key as AnyObject as! NSObject))
            }
        }
        return keys
    }
}

// MARK: - Property lists

extension NSDictionary {
    public func write(to url: URL) throws {
        nashiUnimplemented("NSDictionary.write(to:)")
    }

    public func write(to url: URL, atomically: Bool) -> Bool {
        nashiUnimplemented("NSDictionary.write(to:atomically:)")
    }

    public func write(toFile path: String, atomically useAuxiliaryFile: Bool) -> Bool {
        nashiUnimplemented("NSDictionary.write(toFile:atomically:)")
    }

    public convenience init?(contentsOf url: URL) {
        nashiUnimplemented("NSDictionary.init(contentsOf:)")
    }

    public convenience init(contentsOf url: URL, error: ()) throws {
        nashiUnimplemented("NSDictionary.init(contentsOf:error:)")
    }

    public convenience init?(contentsOfFile path: String) {
        nashiUnimplemented("NSDictionary.init(contentsOfFile:)")
    }
}

// MARK: - File attributes

/// A key of a file-attribute dictionary, and the value of its type, are on Objective-C's side the
/// strings they wrap, so the dictionary FileManager answers is one of string keys (F11).
extension FileAttributeKey: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSString

    public func _bridgeToObjectiveC() -> NSString {
        rawValue._bridgeToObjectiveC()
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSString, result: inout FileAttributeKey?) {
        result = FileAttributeKey(rawValue: String._unconditionallyBridgeFromObjectiveC(source))
    }

    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSString, result: inout FileAttributeKey?) -> Bool {
        result = FileAttributeKey(rawValue: String._unconditionallyBridgeFromObjectiveC(source))
        return true
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSString?) -> FileAttributeKey {
        FileAttributeKey(rawValue: String._unconditionallyBridgeFromObjectiveC(source))
    }
}

extension FileAttributeType: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSString

    public func _bridgeToObjectiveC() -> NSString {
        rawValue._bridgeToObjectiveC()
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSString, result: inout FileAttributeType?) {
        result = FileAttributeType(rawValue: String._unconditionallyBridgeFromObjectiveC(source))
    }

    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSString, result: inout FileAttributeType?) -> Bool {
        result = FileAttributeType(rawValue: String._unconditionallyBridgeFromObjectiveC(source))
        return true
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSString?) -> FileAttributeType {
        FileAttributeType(rawValue: String._unconditionallyBridgeFromObjectiveC(source))
    }
}

extension NSDictionary {
    /// D41: the value under the key of a file-attribute dictionary, read as an unsigned integer
    /// of 64 bits from a number, or from a string by its integer value (F10); 0 when the key is
    /// missing. Another kind of object has no integer value to give.
    private func integer(_ key: FileAttributeKey, _ api: String) -> UInt64 {
        switch object(forKey: key.rawValue) {
        case nil:
            return 0
        case let number as NSNumber:
            return number.uint64Value
        case let string as NSString:
            return UInt64(bitPattern: string.longLongValue)
        default:
            nashiUnimplemented(api)
        }
    }

    private func flag(_ key: FileAttributeKey, _ api: String) -> Bool {
        switch object(forKey: key.rawValue) {
        case nil:
            return false
        case let number as NSNumber:
            return number.boolValue
        case let string as NSString:
            return string.boolValue
        default:
            nashiUnimplemented(api)
        }
    }

    public func fileSize() -> UInt64 {
        integer(.size, "NSDictionary.fileSize()")
    }

    public func fileType() -> String? {
        object(forKey: FileAttributeKey.type.rawValue) as? String
    }

    public func fileCreationDate() -> Date? {
        object(forKey: FileAttributeKey.creationDate.rawValue) as? Date
    }

    public func fileModificationDate() -> Date? {
        object(forKey: FileAttributeKey.modificationDate.rawValue) as? Date
    }

    public func filePosixPermissions() -> Int {
        Int(truncatingIfNeeded: integer(.posixPermissions, "NSDictionary.filePosixPermissions()"))
    }

    public func fileOwnerAccountID() -> NSNumber? {
        object(forKey: FileAttributeKey.ownerAccountID.rawValue) as? NSNumber
    }

    public func fileOwnerAccountName() -> String? {
        object(forKey: FileAttributeKey.ownerAccountName.rawValue) as? String
    }

    public func fileGroupOwnerAccountID() -> NSNumber? {
        object(forKey: FileAttributeKey.groupOwnerAccountID.rawValue) as? NSNumber
    }

    public func fileGroupOwnerAccountName() -> String? {
        object(forKey: FileAttributeKey.groupOwnerAccountName.rawValue) as? String
    }

    public func fileExtensionHidden() -> Bool {
        flag(.extensionHidden, "NSDictionary.fileExtensionHidden()")
    }

    public func fileIsImmutable() -> Bool {
        flag(.immutable, "NSDictionary.fileIsImmutable()")
    }

    public func fileIsAppendOnly() -> Bool {
        flag(.appendOnly, "NSDictionary.fileIsAppendOnly()")
    }

    public func fileSystemFileNumber() -> Int {
        Int(truncatingIfNeeded: integer(.systemFileNumber, "NSDictionary.fileSystemFileNumber()"))
    }

    public func fileSystemNumber() -> Int {
        Int(truncatingIfNeeded: integer(.systemNumber, "NSDictionary.fileSystemNumber()"))
    }

    /// The pages give the result as OSType, the four-character code of 32 bits, which the
    /// target does not name; UInt32 is that type.
    public func fileHFSTypeCode() -> UInt32 {
        UInt32(truncatingIfNeeded: integer(.hfsTypeCode, "NSDictionary.fileHFSTypeCode()"))
    }

    public func fileHFSCreatorCode() -> UInt32 {
        UInt32(truncatingIfNeeded: integer(.hfsCreatorCode, "NSDictionary.fileHFSCreatorCode()"))
    }
}
