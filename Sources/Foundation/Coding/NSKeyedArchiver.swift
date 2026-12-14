// SPDX-License-Identifier: Apache-2.0
// docs/spec/Foundation/NSCoding.md D14-D22. The property-list envelope and the distinction
// between inline scalars and references follow A3-A9, N6 and O1-O2.

import FoundationEssentials
internal import Synchronization

internal let archiveVersion = 100000

private final class EncodingScope {
    let fields = NSMutableDictionary()
    var position = 0

    func next() -> String {
        defer { position += 1 }
        return "$\(position)"
    }
}

@_silgen_name("_NashiStringHasFrozenStorage")
private func stringHasFrozenStorage(_ string: NSString) -> CInt

// D14, Y15 and NSError.md D36. Swift's storage families descend from the
// private bases in swiftlang/swift stdlib/public/stubs/SwiftNativeNSXXXBase.mm.gyb.
private func storageCodingClass(_ object: AnyObject) -> AnyClass {
    let cls: AnyClass = object_getClass(object) ?? type(of: object)
    // Y15: inherited collection coding describes the cluster, even for an app subclass.
    if object is NSArray { return object is NSMutableArray ? NSMutableArray.self : NSArray.self }
    if object is NSDictionary { return object is NSMutableDictionary ? NSMutableDictionary.self : NSDictionary.self }
    // Foundation/UUID, C2. The concrete UUID uses its public superclass in archives.
    if cls == ConcreteUUID.self { return NSUUID.self }
    // Foundation/TimeZone, archive_offset_zone.
    if cls == NSFixedOffsetTimeZone.self { return NSTimeZone.self }
    // NSArray.md F8. Frozen string storage represents an immutable string.
    if let string = object as? NSString, stringHasFrozenStorage(string) != 0 {
        return NSString.self
    }
    switch String(cString: class_getName(cls)) {
    case "_NashiUTF16String": return NSString.self
    case "_NashiSet", "_NashiSingleObjectSet": return NSSet.self
    case "_NashiMutableSet": return NSMutableSet.self
    case "__SwiftNativeNSError": return NSError.self
    default: break
    }
    if object is NSString {
        // Y15. Strings with their own character storage restore through the cluster base.
        let base: AnyClass = object is NSMutableString ? NSMutableString.self : NSString.self
        let character = sel_registerName("characterAtIndex:")
        if class_getInstanceMethod(cls, character) != class_getInstanceMethod(base, character) {
            return base
        }
    }
    var parent: AnyClass? = class_getSuperclass(cls)
    while let base = parent {
        switch String(cString: class_getName(base)) {
        case "__SwiftNativeNSStringBase": return NSString.self
        case "__SwiftNativeNSSetBase": return NSSet.self
        default: parent = class_getSuperclass(base)
        }
    }
    return cls
}

// Measurement.md U8, U11 and U12. A cluster can archive a public class.
private func defaultCodingClass(_ object: AnyObject) -> AnyClass {
    let storageClass: AnyClass = storageCodingClass(object)
    guard storageClass == (object_getClass(object) ?? type(of: object)) else { return storageClass }
    // NSCoding.md Y15. A decimal number round-trips as its own class.
    if storageClass == NSDecimalNumber.self { return storageClass }
    switch object {
    case is NSMutableString: return NSMutableString.self
    case is NSString: return NSString.self
    case is NSMutableData: return NSMutableData.self
    case is NSData: return NSData.self
    case is NSNumber: return NSNumber.self
    case is NSValue: return NSValue.self
    case is NSCountedSet: return storageClass
    case is NSMutableSet: return NSMutableSet.self
    case is NSSet: return NSSet.self
    case is NSDate: return NSDate.self
    case is NSUUID: return NSUUID.self
    case is NSMutableOrderedSet: return NSMutableOrderedSet.self
    case is NSOrderedSet: return NSOrderedSet.self
    case is NSMutableAttributedString: return NSMutableAttributedString.self
    case is NSAttributedString: return NSAttributedString.self
    default: return storageClass
    }
}

extension NSObject {
    // NSArray.md F8 and F10, and Measurement.md U13.
    @objc open var classForCoder: AnyClass { defaultCodingClass(self) }

    @objc open var classForKeyedArchiver: AnyClass? { classForCoder }
}

@objc(NSKeyedArchiver)
open class NSKeyedArchiver: NSCoder {
    private var scope = EncodingScope()
    private var objects: [AnyObject] = ["$null" as NSString]
    private var identities: [ObjectIdentifier: KeyedArchiverUID] = [:]
    private var held: [AnyObject] = []
    private var rangeComponentNumbers: [UInt: NSNumber] = [:]
    private var conditionalSlots: [ObjectIdentifier: Int] = [:]
    private var pending: [ObjectIdentifier: [(EncodingScope, NSString, KeyedArchiverUID)]] = [:]
    private var classReferences: [ObjectIdentifier: KeyedArchiverUID] = [:]
    private var dictionaryOrder: [ObjectIdentifier: [NSString]] = [:]
    private var sharedStrings: [Data: KeyedArchiverUID]?
    private var destination: NSMutableData?
    private var finished: Data?
    private var secure: Bool
    private var throwsOnFailure = false
    private var encodingFailure: NSError?

    public init(requiringSecureCoding requiresSecureCoding: Bool) {
        secure = requiresSecureCoding
        super.init()
    }

    @available(iOS, introduced: 10.0, deprecated: 12.0)
    public override convenience init() {
        self.init(requiringSecureCoding: false)
    }

    @available(iOS, introduced: 2.0, deprecated: 12.0)
    public convenience init(forWritingWith data: NSMutableData) {
        self.init(requiringSecureCoding: false)
        destination = data
    }

    // docs/spec/Foundation/NSCoding.md A1, A2.
    open override var systemVersion: UInt32 { 2000 }

    open override func version(forClassName className: String) -> Int {
        codingVersion(className)
    }

    // docs/spec/Foundation/NSCoding.md D4, A1.
    open override var allowsKeyedCoding: Bool { true }
    open override var requiresSecureCoding: Bool {
        get { secure }
        set { secure = newValue }
    }

    open var outputFormat: PropertyListSerialization.PropertyListFormat = .binary {
        willSet { precondition(newValue == .binary || newValue == .xml) }
    }

    open var encodedData: Data {
        if finished == nil { finishEncoding() }
        return finished!
    }

    open func finishEncoding() {
        guard finished == nil else { return }
        let archive: NSDictionary = [
            "$archiver": "NSKeyedArchiver", "$version": archiveVersion,
            "$objects": NSArray(array: objects), "$top": scope.fields
        ]
        do {
            let data = try PropertyListSerialization.data(fromPropertyList: archive, format: outputFormat, options: 0)
            finished = data
            destination?.setData(data)
        } catch {
            fatalError("Cannot serialize keyed archive: \(error)")
        }
    }

    open class func archivedData(withRootObject object: Any, requiringSecureCoding requiresSecureCoding: Bool) throws -> Data {
        let coder = NSKeyedArchiver(requiringSecureCoding: requiresSecureCoding)
        coder.throwsOnFailure = true
        coder.encode(object, forKey: NSKeyedArchiveRootObjectKey)
        if let failure = coder.encodingFailure { throw failure }
        return coder.encodedData
    }

    @available(iOS, introduced: 2.0, deprecated: 12.0)
    open class func archivedData(withRootObject rootObject: Any) -> Data {
        try! archivedData(withRootObject: rootObject, requiringSecureCoding: false)
    }

    @available(iOS, introduced: 2.0, deprecated: 12.0)
    open class func archiveRootObject(_ rootObject: Any, toFile path: String) -> Bool {
        do {
            let data = try archivedData(withRootObject: rootObject, requiringSecureCoding: false)
            try data.write(to: URL(fileURLWithPath: path), options: .atomic)
            return true
        } catch {
            return false
        }
    }

    // D20. Only lookup for writing consults both tables.
    private static let names = Mutex<[ObjectIdentifier: String]>([:])
    private var names: [ObjectIdentifier: String] = [:]

    open class func setClassName(_ codedName: String?, for cls: AnyClass) {
        names.withLock { $0[ObjectIdentifier(cls)] = codedName }
    }

    open class func className(for cls: AnyClass) -> String? {
        names.withLock { $0[ObjectIdentifier(cls)] }
    }

    open func setClassName(_ codedName: String?, for cls: AnyClass) {
        names[ObjectIdentifier(cls)] = codedName
    }

    open func className(for cls: AnyClass) -> String? {
        names[ObjectIdentifier(cls)]
    }

    private func classReference(_ cls: AnyClass) -> KeyedArchiverUID {
        let id = ObjectIdentifier(cls)
        if let known = classReferences[id] { return known }
        var hierarchy: [String] = []
        var current: AnyClass? = cls
        while let type = current {
            hierarchy.append(String(cString: class_getName(type)))
            current = class_getSuperclass(type)
        }
        let mapped = className(for: cls) ?? Self.className(for: cls)
        var info: [String: Any] = ["$classname": mapped ?? hierarchy[0]]
        if mapped == nil && cls != NSLocalTimeZone.self { info["$classes"] = hierarchy }
        let reference = KeyedArchiverUID(UInt32(objects.count))
        classReferences[id] = reference
        objects.append(info as NSDictionary)
        return reference
    }

    private func store(_ value: Any?, at key: String, conditional: Bool = false, shareString: Bool = true) {
        precondition(finished == nil)
        let field = key as NSString
        guard let value else {
            scope.fields.setObject(KeyedArchiverUID(0), forKey: field)
            return
        }
        let object = value as AnyObject
        // NSCoding.md Y3. The getter runs in the caller's scope on every write.
        let cls: AnyClass = Self.codingClass(object)
        let id = ObjectIdentifier(object)
        if conditional && identities[id] == nil {
            held.append(object)
            if conditionalSlots[id] == nil {
                conditionalSlots[id] = objects.count
                objects.append(objects[0])
            }
            let placeholder = KeyedArchiverUID(0)
            pending[id, default: []].append((scope, field, placeholder))
            scope.fields.setObject(placeholder, forKey: field)
            return
        }
        if let uid = reference(to: object, codingClass: cls, shareString: shareString) {
            scope.fields.setObject(uid, forKey: field)
        }
    }

    // NSRegularExpression.md R8. Boxed unsigned range components below 2^55 share a reference.
    internal func encodeRangeComponent(_ value: UInt, forKey key: String) {
        guard UInt64(value) < (1 << 55) else {
            encode(NSNumber(value: value), forKey: key)
            return
        }
        let number = rangeComponentNumbers[value] ?? NSNumber(value: value)
        rangeComponentNumbers[value] = number
        encode(number, forKey: key)
    }

    // NSCoding.md Y10. The list is inline, each member uses the same table as a single object.
    internal func encodeReferences(_ members: [Any], forKey key: String) {
        precondition(finished == nil)
        var references: [KeyedArchiverUID] = []
        for member in members {
            let object = member as AnyObject
            guard let uid = reference(to: object, codingClass: Self.codingClass(object)) else { return }
            references.append(uid)
        }
        put(NSArray(array: references), at: key)
    }

    internal func rejectInvalidCodingValue() {
        guard throwsOnFailure else { fatalError("Object does not support the requested coding") }
        if encodingFailure == nil {
            encodingFailure = codingError(NSCoderInvalidValueError)
        }
    }

    // URLCredential.md records the traversal of authentication property lists.
    internal func withDictionaryOrder(_ order: [ObjectIdentifier: [NSString]], _ encode: () -> Void) {
        let previous = dictionaryOrder
        dictionaryOrder = order
        defer { dictionaryOrder = previous }
        encode()
    }

    internal func orderedKeys(for dictionary: NSDictionary) -> [NSString]? {
        dictionaryOrder[ObjectIdentifier(dictionary)]
    }

    // URLRequest.md U38. Share immutable strings throughout a request's object graph.
    internal func withSharedStrings(_ encode: () -> Void) {
        let ownsTable = sharedStrings == nil
        if ownsTable { sharedStrings = [:] }
        defer { if ownsTable { sharedStrings = nil } }
        encode()
    }

    internal func encodeUnsharedString(_ value: String, forKey key: String?) {
        store(NSString(string: value), at: key.map(escaped) ?? scope.next(), shareString: false)
    }

    // Measurement.md U5 and U12. Check initializer ownership on the app class
    // named by the archive, since that is the class the decoder will instantiate.
    private static func supportsSecureArchive(_ object: AnyObject, codingClass cls: AnyClass) -> Bool {
        guard (type(of: object) as? NSSecureCoding.Type)?.supportsSecureCoding == true,
              (cls == type(of: object) || (cls as? NSSecureCoding.Type)?.supportsSecureCoding == true)
        else { return false }
        let superclass: AnyClass? = class_getSuperclass(cls)
        let qualifiedName = String(reflecting: cls)
        // A runtime-created subclass can reflect as its Swift superclass.
        if qualifiedName.hasPrefix("Foundation."),
           let declaredType = _typeByName(qualifiedName),
           ObjectIdentifier(declaredType) == ObjectIdentifier(cls) {
            return true
        }
        let initializer = sel_registerName("initWithCoder:")
        guard let method = class_getInstanceMethod(cls, initializer) else { return true }
        if let inherited = class_getInstanceMethod(superclass, initializer),
           unsafeBitCast(method_getImplementation(method), to: UInt.self) ==
           unsafeBitCast(method_getImplementation(inherited), to: UInt.self) {
            return true
        }
        let selector = sel_registerName("supportsSecureCoding")
        guard let superclass, superclass is NSSecureCoding.Type else { return true }
        guard let method = class_getClassMethod(cls, selector),
              let inherited = class_getClassMethod(superclass, selector) else { return false }
        return unsafeBitCast(method_getImplementation(method), to: UInt.self) !=
            unsafeBitCast(method_getImplementation(inherited), to: UInt.self)
    }

    private static func codingClass(_ object: AnyObject) -> AnyClass {
        let substitutedClass: AnyClass? = (object as? NSObject)?.classForKeyedArchiver
        return substitutedClass ?? defaultCodingClass(object)
    }

    private func reference(to object: AnyObject, codingClass: AnyClass, shareString: Bool = true) -> KeyedArchiverUID? {
        let id = ObjectIdentifier(object)
        if let known = identities[id] { return known }
        guard let coding = object as? NSCoding,
              !secure || Self.supportsSecureArchive(object, codingClass: codingClass) else {
            rejectInvalidCodingValue()
            return nil
        }

        held.append(object)
        // R1, R4, R9 and PropertyList.md D2. Only built-in immutable values
        // can be leaves. Check the storage class before applying coding substitutions.
        let cls: AnyClass = storageCodingClass(object)
        let stringBytes: Data?
        if shareString, sharedStrings != nil, cls == NSString.self, let string = object as? NSString {
            stringBytes = Data((string as String).utf8)
        } else {
            stringBytes = nil
        }
        let match = stringBytes.flatMap { sharedStrings?[$0] }
        let slot = conditionalSlots.removeValue(forKey: id) ?? objects.count
        if match == nil && slot == objects.count { objects.append(objects[0]) }
        let reference = match ?? KeyedArchiverUID(UInt32(slot))
        identities[id] = reference
        for (owner, key, placeholder) in pending.removeValue(forKey: id) ?? [] {
            if owner.fields.object(forKey: key) as AnyObject? === placeholder {
                owner.fields.setObject(reference, forKey: key)
            }
        }

        if match != nil { return reference }
        if let stringBytes { sharedStrings?[stringBytes] = reference }
        if cls == NSString.self || cls == NSNumber.self || cls == NSData.self ||
            (cls == NSMutableString.self && object.copy() as AnyObject === object) {
            objects[slot] = object
            return reference
        }
        let parent = scope
        scope = EncodingScope()
        let fields = scope.fields
        objects[slot] = fields
        defer { scope = parent }
        let encode = sel_registerName("encodeWithCoder:")
        if let method = class_getInstanceMethod(object_getClass(object), encode) {
            typealias Encode = @convention(c) (AnyObject, Selector, NSCoder) -> Void
            unsafeBitCast(method_getImplementation(method), to: Encode.self)(object, encode, self)
        } else {
            coding.encode(with: self)
        }
        fields.setObject(classReference(codingClass), forKey: "$class" as NSString)
        return reference
    }

    internal func encodeString(_ string: NSString) {
        put(NSString(string: string), at: "NS.string")
    }

    private func escaped(_ key: String) -> String {
        key.utf8.first == UInt8(ascii: "$") ? "$" + key : key
    }

    // NSCoding.md Y10. NSMutableString stores its text as an inline plist string.
    internal func encodeInlineString(_ string: NSString, forKey key: String) {
        put(string, at: escaped(key))
    }

    private func put(_ value: Any, at key: String) {
        precondition(finished == nil)
        scope.fields.setObject(value, forKey: key as NSString)
    }

    open override func encode(_ object: Any?, forKey key: String) { store(object, at: escaped(key)) }
    open override func encodeConditionalObject(_ object: Any?, forKey key: String) {
        store(object, at: escaped(key), conditional: true)
    }

    @available(*, unavailable, message: "Use encode(_:forKey:) with Int32")
    open override func encodeCInt(_ value: Int32, forKey key: String) { encode(value, forKey: key) }

    open override func encode(_ value: Bool, forKey key: String) { put(NSNumber(value: value), at: escaped(key)) }
    open override func encode(_ value: Int32, forKey key: String) { put(NSNumber(value: value), at: escaped(key)) }
    open override func encode(_ value: Int64, forKey key: String) { put(NSNumber(value: value), at: escaped(key)) }
    open override func encode(_ value: Float, forKey key: String) { put(NSNumber(value: value), at: escaped(key)) }
    open override func encode(_ value: Double, forKey key: String) { put(NSNumber(value: value), at: escaped(key)) }

    open override func encodeBytes(_ bytes: UnsafePointer<UInt8>?, length: Int, forKey key: String) {
        precondition(length >= 0 && (bytes != nil || length == 0))
        if let bytes {
            put(NSData(bytes: bytes, length: length), at: escaped(key))
        } else {
            store(nil, at: escaped(key))
        }
    }

    @nonobjc public func encodeEncodable<T: Encodable>(_ value: T, forKey key: String) throws {
        // Y10b. Scalar numbers take the overridable object path.
        if let number = value as? NSNumber {
            encode(number, forKey: key)
            return
        }
        do {
            let encoded = try PropertyListEncoder().encode([value])
            put(encoded as NSData, at: escaped(key))
        } catch EncodingError.invalidValue(let input, let context) {
            // swift-foundation wraps errors from encode(to:) in
            // Sources/FoundationEssentials/PropertyList/PlistEncoder.swift.
            if let cause = context.underlyingError { throw cause }
            throw EncodingError.invalidValue(input, context)
        }
    }

    internal func encodePositionalInteger(_ value: Int64) {
        put(NSNumber(value: value), at: scope.next())
    }

    open override func encode(_ object: Any?) { store(object, at: scope.next()) }
    open override func encodeConditionalObject(_ object: Any?) { store(object, at: scope.next(), conditional: true) }
    open override func encode(_ data: Data) { put(data as NSData, at: scope.next()) }

    open override func encodeValue(ofObjCType type: UnsafePointer<CChar>, at addr: UnsafeRawPointer) {
        let size = TypeEncoding.codingSize(of: type)
        put(NSData(bytes: addr, length: size), at: scope.next())
    }

    open override func encodeBytes(_ byteaddr: UnsafeRawPointer?, length: Int) {
        put(NSData(bytes: byteaddr, length: length), at: scope.next())
    }
}
