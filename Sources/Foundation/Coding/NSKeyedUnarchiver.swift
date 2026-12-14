// SPDX-License-Identifier: Apache-2.0
// docs/spec/Foundation/NSCoding.md D23-D32, F1-F12, O3-O7, S1-S11.
// References index the archive's object table. Each initialization gets its own key space.

import FoundationEssentials
internal import Synchronization

private struct DecodingScope {
    let fields: NSDictionary
    var position = 0
    var allowsNilObject = false
    var interrupted = false

    mutating func next() -> String {
        defer { position += 1 }
        return "$\(position)"
    }
}

@objc(NSKeyedUnarchiver)
open class NSKeyedUnarchiver: NSCoder {
    private let objects: NSArray
    private var scope: DecodingScope
    private var decoded: [Int: Result<AnyObject?, any Error>] = [:]
    private var allowed: [AnyClass]?
    private var secure = true
    private var startedDecoding = false
    private var finished = false
    private let empty = UnsafeMutablePointer<UInt8>.allocate(capacity: 1)

    deinit { empty.deallocate() }

    public init(forReadingFrom data: Data) throws {
        guard let archive = try? PropertyListSerialization.propertyList(from: data, format: nil) as? NSDictionary,
              let version = archive.object(forKey: "$version") as? NSNumber, version.int64Value == archiveVersion,
              let top = archive.object(forKey: "$top") as? NSDictionary,
              let objects = archive.object(forKey: "$objects") as? NSArray, objects.count > 0 else { throw codingError() }
        self.objects = objects
        scope = DecodingScope(fields: top)
        super.init()
        returningErrors = true
    }

    @available(iOS, introduced: 2.0, deprecated: 12.0)
    public override init() {
        fatalError("NSKeyedUnarchiver requires archive data")
    }

    @available(iOS, introduced: 2.0, deprecated: 12.0)
    public convenience init(forReadingWith data: Data) {
        try! self.init(legacyData: data)
    }

    private convenience init(legacyData data: Data) throws {
        try self.init(forReadingFrom: data)
        secure = false
        returningErrors = false
    }

    // docs/spec/Foundation/NSCoding.md Y11. Assume the writer's version.
    open override var systemVersion: UInt32 { 2000 }

    open override func version(forClassName className: String) -> Int {
        codingVersion(className)
    }

    // docs/spec/Foundation/NSCoding.md D4.
    open override var allowsKeyedCoding: Bool { true }
    open override var requiresSecureCoding: Bool {
        get { secure }
        set {
            // S11. Even assigning the current value is forbidden after decoding starts.
            precondition(!startedDecoding, "Cannot change secure coding after decoding has started")
            secure = newValue
        }
    }

    open override var decodingFailurePolicy: DecodingFailurePolicy {
        get { super.decodingFailurePolicy }
        set { returningErrors = newValue == .setErrorAndReturn }
    }

    open override var allowedClasses: Set<AnyHashable>? {
        guard let allowed else { return nil }
        return NSSet(array: allowed) as? Set<AnyHashable>
    }

    open func finishDecoding() { finished = true }

    // D31. The instance map takes precedence, including for a known class.
    private static let classes = Mutex<[String: AnyClass]>([:])
    private var classes: [String: AnyClass] = [:]

    open class func setClass(_ cls: AnyClass?, forClassName codedName: String) {
        classes.withLock { $0[codedName] = cls }
    }

    open class func `class`(forClassName codedName: String) -> AnyClass? {
        classes.withLock { $0[codedName] }
    }

    open func setClass(_ cls: AnyClass?, forClassName codedName: String) {
        classes[codedName] = cls
    }

    open func `class`(forClassName codedName: String) -> AnyClass? {
        classes[codedName]
    }

    private func field(_ key: String) -> Any? {
        startedDecoding = true
        return lookupField(key)
    }

    private func lookupField(_ key: String) -> Any? {
        precondition(!finished)
        guard error == nil else {
            scope.interrupted = true
            return nil
        }
        return scope.fields.object(forKey: key as NSString)
    }

    open override func containsValue(forKey key: String) -> Bool {
        lookupField(key) != nil
    }

    private func corrupt<T>(_ fallback: T) -> T {
        failWithError(codingError())
        return fallback
    }

    private enum Kind { case boolean, integer, real }

    private func number(_ key: String, _ expected: Kind) -> NSNumber? {
        guard let value = field(key) else { return nil }
        guard let number = value as? NSNumber else { return corrupt(nil) }
        let kind: Kind
        switch number.contents {
        case .float, .double: kind = .real
        case .integer, .unsigned: kind = number.isBoolean ? .boolean : .integer
        }
        return kind == expected ? number : corrupt(nil)
    }

    @available(*, unavailable, message: "Use decodeInt32(forKey:)")
    open override func decodeCInt(forKey key: String) -> Int32 { decodeInt32(forKey: key) }

    open override func decodeBool(forKey key: String) -> Bool { number(key, .boolean)?.boolValue ?? false }
    open override func decodeDouble(forKey key: String) -> Double { number(key, .real)?.doubleValue ?? 0 }
    open override func decodeInt64(forKey key: String) -> Int64 { number(key, .integer)?.int64Value ?? 0 }

    internal func decodePositionalInteger(at index: Int) -> Int64? {
        number("$" + String(index), .integer)?.int64Value
    }

    // P8. The conversion result is returned even when the overflow stops later reads.
    open override func decodeInt32(forKey key: String) -> Int32 {
        let n = decodeInt64(forKey: key)
        guard let value = Int32(exactly: n) else { return corrupt(Int32(truncatingIfNeeded: n)) }
        return value
    }

    open override func decodeFloat(forKey key: String) -> Float {
        let n = decodeDouble(forKey: key)
        let value = Float(n)
        return n.isFinite && value.isInfinite ? corrupt(value) : value
    }

    // NSCoding.md Y10. Only an inline plist string is valid in this field.
    internal func decodeInlineString(forKey key: String) -> NSString? {
        field(key) as? NSString
    }

    private func bytes(_ key: String, _ length: UnsafeMutablePointer<Int>?) -> UnsafePointer<UInt8>? {
        length?.pointee = 0
        guard let value = field(key) else { return nil }
        if let uid = value as? KeyedArchiverUID, uid.value == 0 { return nil }
        guard let data = value as? NSData else { return corrupt(nil) }
        length?.pointee = data.length
        return data.length == 0 ? UnsafePointer(empty) : data.bytes.assumingMemoryBound(to: UInt8.self)
    }

    open override func decodeBytes(forKey key: String, returnedLength lengthp: UnsafeMutablePointer<Int>?) -> UnsafePointer<UInt8>? {
        bytes(key, lengthp)
    }

    open override func decodeBytes(withReturnedLength lengthp: UnsafeMutablePointer<Int>) -> UnsafeMutableRawPointer? {
        UnsafeMutableRawPointer(mutating: bytes(scope.next(), lengthp))
    }

    open override func decodeData() -> Data? {
        guard let value = field(scope.next()) else { return nil }
        guard let data = value as? Data else { return corrupt(nil) }
        return data
    }

    private func readValue(_ type: UnsafePointer<CChar>, _ data: UnsafeMutableRawPointer, capacity: Int?) {
        let size = TypeEncoding.codingSize(of: type)
        if let capacity, size > capacity {
            fatalError("Insufficient storage for decoded value")
        }
        guard let value = field(scope.next()) else { return }
        guard let bytes = value as? NSData, bytes.length == size else { return corrupt(()) }
        if size > 0 { data.copyMemory(from: bytes.bytes, byteCount: size) }
    }

    @available(iOS, introduced: 2.0, deprecated: 27.3)
    open override func decodeValue(ofObjCType type: UnsafePointer<CChar>, at data: UnsafeMutableRawPointer) {
        readValue(type, data, capacity: nil)
    }

    open override func decodeValue(ofObjCType type: UnsafePointer<CChar>, at data: UnsafeMutableRawPointer, size: Int) {
        readValue(type, data, capacity: size)
    }

    open override func decodeObject() -> Any? { decodeObject(forKey: scope.next()) }

    @nonobjc open override func decodeObject(of classes: [AnyClass]?, forKey key: String) -> Any? {
        let previous = allowed
        if secure { allowed = classes }
        defer { allowed = previous }
        return decodeObject(forKey: key)
    }

    private func accepts(_ cls: AnyClass) -> Bool {
        guard secure else { return true }
        guard let allowed else { return false }
        return matchesAllowedClass(cls, allowed: allowed)
            && (cls as? NSSecureCoding.Type)?.supportsSecureCoding == true
    }

    private func matchesAllowedClass(_ cls: AnyClass, allowed: [AnyClass]) -> Bool {
        // NSOrderedSet.md Y10. The two public ordered-set classes share an allowlist entry.
        if cls == NSOrderedSet.self && allowed.contains(where: { $0 == NSMutableOrderedSet.self }) {
            return true
        }
        var current: AnyClass? = cls
        while let type = current {
            if allowed.contains(where: { $0 == type }) {
                return true
            }
            current = class_getSuperclass(type)
        }
        // NSCoding.md D8/D30 and NSAttributedString.md W12. A Foundation
        // mutable counterpart admits its immutable base, unlike other subclasses.
        let name = String(cString: class_getName(cls))
        guard name.hasPrefix("NS"), !name.hasPrefix("NSMutable"),
              let foundation = class_getImageName(NSKeyedUnarchiver.self),
              let image = class_getImageName(cls), String(cString: image) == String(cString: foundation)
        else { return false }
        let mutableName = "NSMutable" + name.dropFirst(2)
        return allowed.contains { candidate in
            guard class_getSuperclass(candidate) == cls,
                  String(cString: class_getName(candidate)) == mutableName,
                  let image = class_getImageName(candidate)
            else { return false }
            return String(cString: image) == String(cString: foundation)
        }
    }

    // NSCoding.md Y15 checks application classes. Foundation classes can inherit
    // secure support (Locale.md U26, URLRequest.md U28–U30, URLResponse.md O6).
    private func declaresSecureCoding(_ cls: AnyClass) -> Bool {
        if let image = class_getImageName(cls),
           let foundation = class_getImageName(NSKeyedUnarchiver.self),
           strcmp(image, foundation) == 0 {
            return true
        }
        guard let superclass = class_getSuperclass(cls) else { return true }
        let support = sel_registerName("supportsSecureCoding")
        guard let method = class_getClassMethod(cls, support) else { return true }
        return method != class_getClassMethod(superclass, support)
    }

    private func classForObject(_ fields: NSDictionary) -> AnyClass? {
        guard let uid = fields.object(forKey: "$class") as? KeyedArchiverUID,
              Int(uid.value) < objects.count,
              let info = objects.object(at: Int(uid.value)) as? NSDictionary,
              let name = info.object(forKey: "$classname") as? String,
              !name.utf8.contains(0) else { return nil }
        return self.class(forClassName: name) ?? Self.class(forClassName: name) ?? objc_lookUpClass(name)
    }

    open override func decodeObject(forKey key: String) -> Any? {
        guard let value = field(key) else { return nil }
        return resolve(value, key: key)
    }

    // Y10, S10. Resolve every reference under the enclosing allowed-class list.
    internal func decodeReferences(forKey key: String) -> [Any]? {
        guard error == nil else { return nil }
        guard let list = field(key) as? NSArray else { return corrupt(nil) }
        var members: [Any] = []
        for item in list {
            guard let object = resolve(item, key: key), error == nil else {
                if error == nil { failWithError(codingError(NSCoderValueNotFoundError)) }
                return nil
            }
            members.append(object)
        }
        return members
    }

    // S10. Include the enclosing field and each allowed class once.
    private func unexpectedClass(_ cls: AnyClass, key: String) -> Any? {
        func describe(_ type: AnyClass) -> String {
            let address = UInt(bitPattern: ObjectIdentifier(type))
            return "'\(NSStringFromClass(type))' (0x\(String(address, radix: 16)))"
        }
        var seen = Set<ObjectIdentifier>()
        let names = (allowed ?? []).filter { seen.insert(ObjectIdentifier($0)).inserted }
            .map { "    \"\(describe($0))\"" }.joined(separator: ",\n")
        let reason = "value for key '\(key)' was of unexpected class \(describe(cls)).\nAllowed classes are:\n {(\n\(names)\n)}"
        failWithError(codingError(debug: reason))
        return nil
    }

    private func resolve(_ value: Any, key: String) -> Any? {
        guard let uid = value as? KeyedArchiverUID else {
            failWithError(codingError(value is NSNumber ? NSCoderValueNotFoundError : NSCoderReadCorruptError))
            return nil
        }
        let index = Int(uid.value)
        if index == 0 { return nil }
        guard index < objects.count else { return corrupt(nil) }
        let entry = objects.object(at: index)
        if let known = decoded[index] {
            switch known {
            case .failure(let error):
                failWithError(error)
                return nil
            case .success(let value):
                guard let object = value else { return nil }
                // D8, D19. Check the cached instance against the current allowlist.
                // Its archive class was already checked before allocation.
                if entry is NSDictionary && !accepts(type(of: object)) {
                    return unexpectedClass(type(of: object), key: key)
                }
                return object
            }
        }
        if let fields = entry as? NSDictionary {
            guard let cls: AnyClass = classForObject(fields), cls is NSCoding.Type else { return corrupt(nil) }
            guard accepts(cls), !secure || declaresSecureCoding(cls) else {
                return unexpectedClass(cls, key: key)
            }
            return initialize(cls, index: index, fields: fields)
        }
        // S1-S2. Direct property-list leaves are read even on a class mismatch. The
        // single-class overload still casts the returned object to its requested type.
        let result: AnyObject
        if let string = entry as? NSString {
            result = NSString(string: string)
        } else if let data = entry as? NSData {
            // PropertyList.md M1: even immutable data comes back mutable after unarchiving.
            result = NSMutableData(bytes: data.bytes, length: data.length)
        } else if entry is NSNumber || entry is NSDate {
            result = entry as AnyObject
        } else {
            return corrupt(nil)
        }
        decoded[index] = .success(result)
        return result
    }

    internal func allowNilDecodedObject() {
        scope.allowsNilObject = true
    }

    // O3. A back reference must see the allocation while init(coder:) is still running.
    private func initialize(_ cls: AnyClass, index: Int, fields: NSDictionary) -> AnyObject? {
        typealias Allocate = @convention(c) (AnyClass, Selector) -> UnsafeMutableRawPointer
        typealias Initialize = @convention(c) (UnsafeMutableRawPointer, Selector, NSCoder) -> UnsafeMutableRawPointer?
        let alloc = sel_registerName("alloc")
        let initialize = sel_registerName("initWithCoder:")
        guard let allocator = class_getMethodImplementation(object_getClass(cls), alloc),
              let initializer = class_getMethodImplementation(cls, initialize) else { return corrupt(nil) }
        let raw = unsafeBitCast(allocator, to: Allocate.self)(cls, alloc)
        decoded[index] = .success(Unmanaged<AnyObject>.fromOpaque(raw).takeUnretainedValue())
        let previous = scope
        scope = DecodingScope(fields: fields)
        defer { scope = previous }
        guard let made = unsafeBitCast(initializer, to: Initialize.self)(raw, initialize, self) else {
            if scope.allowsNilObject && error == nil {
                decoded[index] = .success(nil)
                return nil
            }
            let failure = error ?? codingError(NSCoderValueNotFoundError)
            decoded[index] = .failure(failure)
            if error == nil { failWithError(failure) }
            return nil
        }
        let object = Unmanaged<AnyObject>.fromOpaque(made).takeRetainedValue()
        // F6, Y12(d). Keep a completed object even if the initializer reported
        // an error. A blocked field read left the object incomplete.
        if scope.interrupted, let error {
            decoded[index] = .failure(error)
        } else {
            decoded[index] = .success(object)
        }
        return object
    }

    @nonobjc public func decodeTopLevelDecodable<T: Decodable>(_ type: T.Type, forKey key: String) throws -> T? {
        guard let value = field(key) else { return nil }
        let data: Data
        if let uid = value as? KeyedArchiverUID, Int(uid.value) < objects.count,
           let number = objects.object(at: Int(uid.value)) as? NSNumber {
            data = try PropertyListSerialization.data(fromPropertyList: [number], format: .binary, options: 0)
        } else if let bytes = value as? Data {
            data = bytes
        } else {
            throw DecodingError.dataCorrupted(.init(codingPath: [], debugDescription: "Expected an encoded value"))
        }
        let values = try PropertyListDecoder().decode([T].self, from: data)
        guard values.count == 1 else {
            throw DecodingError.dataCorrupted(.init(codingPath: [], debugDescription: "Expected one encoded value"))
        }
        return values[0]
    }

    @nonobjc public func decodeDecodable<T: Decodable>(_ type: T.Type, forKey key: String) -> T? {
        do {
            return try decodeTopLevelDecodable(type, forKey: key)
        } catch {
            failWithError(codingError(NSCoderValueNotFoundError))
            return nil
        }
    }
}

extension NSKeyedUnarchiver {
    private static func readRoot<T>(_ data: Data, _ read: (NSKeyedUnarchiver, String) -> T) throws -> T {
        let reader = try NSKeyedUnarchiver(forReadingFrom: data)
        defer { reader.finishDecoding() }
        return try reader.topLevel { read(reader, NSKeyedArchiveRootObjectKey) }
    }

    @nonobjc public static func unarchivedObject<T: NSObject & NSCoding>(ofClass cls: T.Type, from data: Data) throws -> T? {
        try unarchivedObject(ofClasses: [cls], from: data) as? T
    }

    @nonobjc public static func unarchivedObject(ofClasses classes: [AnyClass], from data: Data) throws -> Any? {
        try readRoot(data) { $0.decodeObject(of: classes, forKey: $1) }
    }

    public class func unarchivedObject(ofClasses classes: Set<AnyHashable>, from data: Data) throws -> Any {
        let types: [AnyClass] = classes.compactMap { $0.base as? AnyClass }
        guard let root = try unarchivedObject(ofClasses: types, from: data) else { throw codingError(NSCoderValueNotFoundError) }
        return root
    }

    @nonobjc public static func unarchivedArrayOfObjects<T: NSObject & NSSecureCoding>(ofClass cls: T.Type, from data: Data) throws -> [T]? {
        try readRoot(data) { $0.decodeArrayOfObjects(ofClass: cls, forKey: $1) }
    }

    @nonobjc public static func unarchivedArrayOfObjects(ofClasses classes: [AnyClass], from data: Data) throws -> [Any]? {
        try readRoot(data) { $0.decodeArrayOfObjects(ofClasses: classes, forKey: $1) }
    }

    @nonobjc public static func unarchivedDictionary<K: NSObject & NSCopying & NSSecureCoding, V: NSObject & NSSecureCoding>(
        ofKeyClass keyClass: K.Type, objectClass: V.Type, from data: Data
    ) throws -> [K: V]? {
        try readRoot(data) { $0.decodeDictionary(withKeyClass: keyClass, objectClass: objectClass, forKey: $1) }
    }

    @nonobjc public static func unarchivedDictionary(
        keysOfClasses keyClasses: [AnyClass], objectsOfClasses objectClasses: [AnyClass], from data: Data
    ) throws -> [AnyHashable: Any]? {
        try readRoot(data) { $0.decodeDictionary(withKeysOfClasses: keyClasses, objectsOfClasses: objectClasses, forKey: $1) }
    }

    @available(iOS, introduced: 9.0, deprecated: 12.0)
    @nonobjc public class func unarchiveTopLevelObjectWithData(_ data: Data) throws -> Any? {
        guard let reader = try? NSKeyedUnarchiver(forReadingFrom: data) else { return nil }
        reader.secure = false
        defer { reader.finishDecoding() }
        return try reader.decodeTopLevelObject(forKey: NSKeyedArchiveRootObjectKey)
    }

    @available(iOS, introduced: 2.0, deprecated: 12.0)
    public class func unarchiveObject(with data: Data) -> Any? {
        NSKeyedUnarchiver(forReadingWith: data).decodeLegacyRoot()
    }

    @available(iOS, introduced: 2.0, deprecated: 12.0)
    public class func unarchiveObject(withFile path: String) -> Any? {
        // Y1. The file API returns nil on archive initialization or root decoding failure.
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: path)),
              let reader = try? NSKeyedUnarchiver(legacyData: data) else { return nil }
        defer { reader.finishDecoding() }
        return try? reader.decodeTopLevelObject(forKey: NSKeyedArchiveRootObjectKey)
    }

    private func decodeLegacyRoot() -> Any? {
        defer { finishDecoding() }
        return decodeObject(forKey: NSKeyedArchiveRootObjectKey)
    }
}
