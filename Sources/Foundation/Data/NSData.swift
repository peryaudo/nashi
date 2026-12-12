// SPDX-License-Identifier: Apache-2.0
// The classes NSData and NSMutableData, `Data.init(referencing:)`, the deallocator
// `virtualMemory` and the conversion between the value type and its class. The members are those
// of https://developer.apple.com/documentation/foundation/nsdata,
// https://developer.apple.com/documentation/foundation/nsmutabledata and the pages of the
// members, with the selectors of the Objective-C side of the same pages; they answer as
// docs/spec/Foundation/ValueClasses.md records (below "memo") and docs/spec/Foundation/Data.md.
// The members that take a block have no selector, as in NSDictionary, nor have those that take a
// URL, which has no class to stand for it in Objective-C here. What reads, writes, searches and
// encodes is the value type's. `description` and `debugDescription` are added in DataSupport.m.
// The conversion and `init(referencing:)` are adapted from swiftlang/swift-foundation,
// Sources/FoundationEssentials/Data/Data+Bridging.swift (the vendored release), and from the
// Foundation overlay as Apple published it (swiftlang/swift, swift-5.4-RELEASE,
// stdlib/public/Darwin/Foundation/Data.swift); the members of _ObjectiveCBridgeable have no page
// and take their names and types from the overlay.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

/// Ends the process where the caller broke what a member asks of its arguments, in every build.
private func requireArgument(_ holds: Bool, _ message: @autoclosure () -> String) {
    if !holds {
        fatalError(message())
    }
}

@objc(NSData)
open class NSData: NSObject, NSCopying, NSMutableCopying, NSSecureCoding {
    /// Who gives the bytes back when the object goes.
    fileprivate enum Holder {
        case allocation
        case caller
        case deallocator((UnsafeMutableRawPointer, Int) -> Void)
        case value(Data)
    }

    /// The bytes; nil while the object has none. A mutable object's are always its own allocation.
    fileprivate var contents: UnsafeMutableRawPointer?
    fileprivate var storedLength = 0
    private var holder = Holder.allocation

    public override init() {
        super.init()
    }

    @objc(initWithBytes:length:)
    public init(bytes: UnsafeRawPointer?, length: Int) {
        requireArgument(length >= 0, "NSData.init(bytes:length:): the length is negative")
        requireArgument(bytes != nil || length == 0, "NSData.init(bytes:length:): no bytes for a length above 0")
        super.init()
        keepCopy(of: bytes, length)
    }

    @objc(initWithBytesNoCopy:length:)
    public init(bytesNoCopy bytes: UnsafeMutableRawPointer, length: Int) {
        requireArgument(length >= 0, "NSData.init(bytesNoCopy:length:): the length is negative")
        super.init()
        take(bytes, length, .allocation)
    }

    @objc(initWithBytesNoCopy:length:freeWhenDone:)
    public init(bytesNoCopy bytes: UnsafeMutableRawPointer, length: Int, freeWhenDone b: Bool) {
        requireArgument(length >= 0, "NSData.init(bytesNoCopy:length:freeWhenDone:): the length is negative")
        super.init()
        take(bytes, length, b ? .allocation : .caller)
    }

    public init(bytesNoCopy bytes: UnsafeMutableRawPointer, length: Int, deallocator: ((UnsafeMutableRawPointer, Int) -> Void)? = nil) {
        requireArgument(length >= 0, "NSData.init(bytesNoCopy:length:deallocator:): the length is negative")
        super.init()
        take(bytes, length, deallocator.map { .deallocator($0) } ?? .caller)
    }

    @objc(initWithData:)
    public init(data: Data) {
        super.init()
        keep(data)
    }

    @objc(initWithContentsOfFile:)
    public init?(contentsOfFile path: String) {
        super.init()
        guard let data = try? Data(_contentsOfFile: path, options: []) else {
            return nil
        }
        keep(data)
    }

    @objc(initWithContentsOfFile:options:error:)
    public init(contentsOfFile path: String, options readOptionsMask: NSData.ReadingOptions = []) throws {
        super.init()
        keep(try Data(_contentsOfFile: path, options: readOptionsMask))
    }

    public init?(contentsOf url: URL) {
        super.init()
        guard let data = try? Data(contentsOf: url) else {
            return nil
        }
        keep(data)
    }

    public init(contentsOf url: URL, options readOptionsMask: NSData.ReadingOptions = []) throws {
        super.init()
        keep(try Data(contentsOf: url, options: readOptionsMask))
    }

    @available(iOS, introduced: 2.0, deprecated: 8.0, message: "Use init(contentsOfFile:options:) with .mappedIfSafe")
    @objc(initWithContentsOfMappedFile:)
    public init?(contentsOfMappedFile path: String) {
        super.init()
        guard let data = try? Data(_contentsOfFile: path, options: .alwaysMapped) else {
            return nil
        }
        keep(data)
    }

    @available(iOS, introduced: 2.0, deprecated: 8.0, message: "Use init(contentsOfFile:options:) with .mappedIfSafe")
    @objc(dataWithContentsOfMappedFile:)
    open class func dataWithContentsOfMappedFile(_ path: String) -> Any? {
        (try? Data(_contentsOfFile: path, options: .alwaysMapped)).map { NSData(data: $0) }
    }

    @objc(initWithBase64EncodedString:options:)
    public init?(base64Encoded base64String: String, options: NSData.Base64DecodingOptions = []) {
        super.init()
        guard let data = NSData.decodedBase64(base64String, options) else {
            return nil
        }
        keep(data)
    }

    @objc(initWithBase64EncodedData:options:)
    public init?(base64Encoded base64Data: Data, options: NSData.Base64DecodingOptions = []) {
        super.init()
        guard let data = NSData.decodedBase64(base64Data, options) else {
            return nil
        }
        keep(data)
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        nashiUnimplemented("NSData.init(coder:)")
    }

    @objc(encodeWithCoder:)
    open func encode(with coder: NSCoder) {
        nashiUnimplemented("NSData.encode(with:)")
    }

    /// True for both classes (docs/spec/Foundation/ValueClasses.md, R1).
    @objc
    open class var supportsSecureCoding: Bool {
        true
    }

    deinit {
        guard let contents else {
            return
        }
        switch holder {
        case .allocation: free(contents)
        case .deallocator(let deallocator): deallocator(contents, storedLength)
        case .caller, .value: break
        }
    }

    private func keepCopy(of bytes: UnsafeRawPointer?, _ length: Int) {
        guard let bytes, length > 0 else {
            return
        }
        guard let copy = malloc(length) else {
            fatalError("NSData: out of memory for \(length) bytes")
        }
        copy.copyMemory(from: bytes, byteCount: length)
        contents = copy
        storedLength = length
    }

    /// Takes a buffer over without a copy. An empty object needs none and a mutable one copies it
    /// (memo, C5 and C6): both give the buffer back at once.
    private func take(_ bytes: UnsafeMutableRawPointer, _ length: Int, _ holder: Holder) {
        if length > 0 && !(self is NSMutableData) {
            contents = bytes
            storedLength = length
            self.holder = holder
            return
        }
        keepCopy(of: bytes, length)
        switch holder {
        case .allocation: free(bytes)
        case .deallocator(let deallocator): deallocator(bytes, length)
        case .caller, .value: break
        }
    }

    /// The contents of a value: an immutable object shares the storage of one that is not inline.
    private func keep(_ data: Data) {
        if !(self is NSMutableData), let storage = data._bridgedStorage, storage.copyWillRetain, let base = storage.base, !storage.range.isEmpty {
            contents = UnsafeMutableRawPointer(mutating: base + storage.range.lowerBound)
            storedLength = storage.range.count
            holder = .value(data)
        } else {
            data.withUnsafeBytes { keepCopy(of: $0.baseAddress, $0.count) }
        }
    }

    // Reading

    @objc(length)
    open var length: Int {
        storedLength
    }

    /// The page says the pointer is nil for an empty object, under a declaration that is not
    /// optional; an object that holds no bytes answers the null address (Data.md, N1).
    @objc(bytes)
    open var bytes: UnsafeRawPointer {
        unsafeBitCast(UnsafeRawPointer(contents), to: UnsafeRawPointer.self)
    }

    /// The bytes as a value that shares them, for the time of the call.
    private func withValue<Result>(_ body: (Data) throws -> Result) rethrows -> Result {
        let length = self.length
        guard length > 0 else {
            return try body(Data())
        }
        return try body(Data(bytesNoCopy: UnsafeMutableRawPointer(mutating: bytes), count: length, deallocator: .none))
    }

    /// Ends the process for a range that is not inside the bytes, the exception the pages name.
    private func requireInside(_ range: NSRange, _ member: StaticString) {
        let length = self.length
        guard range.location >= 0, range.length >= 0, range.location <= length, range.length <= length - range.location else {
            fatalError("NSRangeException: \(member): range {\(range.location), \(range.length)} exceeds data length \(length)")
        }
    }

    @available(iOS, introduced: 2.0, deprecated: 8.0, message: "Use getBytes(_:length:) instead")
    @objc(getBytes:)
    open func getBytes(_ buffer: UnsafeMutableRawPointer) {
        getBytes(buffer, length: length)
    }

    @objc(getBytes:length:)
    open func getBytes(_ buffer: UnsafeMutableRawPointer, length: Int) {
        requireArgument(length >= 0, "NSData.getBytes(_:length:): the length is negative")
        let copied = Swift.min(length, self.length)
        if copied > 0 {
            buffer.copyMemory(from: bytes, byteCount: copied)
        }
    }

    @objc(getBytes:range:)
    open func getBytes(_ buffer: UnsafeMutableRawPointer, range: NSRange) {
        requireInside(range, "NSData.getBytes(_:range:)")
        if range.length > 0 {
            buffer.copyMemory(from: bytes + range.location, byteCount: range.length)
        }
    }

    /// The bytes lie in one region, so the block is called once, for an empty object too (memo, G5).
    open func enumerateBytes(_ block: (UnsafeRawPointer, NSRange, UnsafeMutablePointer<ObjCBool>) -> Void) {
        var stop = ObjCBool(false)
        block(bytes, NSRange(location: 0, length: length), &stop)
    }

    @objc(subdataWithRange:)
    open func subdata(with range: NSRange) -> Data {
        requireInside(range, "NSData.subdata(with:)")
        return range.length == 0 ? Data() : Data(bytes: bytes + range.location, count: range.length)
    }

    /// The location counts from the start of the data, not of the search range (memo, G9).
    @objc(rangeOfData:options:range:)
    open func range(of dataToFind: Data, options mask: NSData.SearchOptions = [], in searchRange: NSRange) -> NSRange {
        requireInside(searchRange, "NSData.range(of:options:in:)")
        guard !dataToFind.isEmpty, searchRange.length >= dataToFind.count else {
            return NSRange(location: NSNotFound, length: 0)
        }
        let window = searchRange.location..<(searchRange.location + searchRange.length)
        guard let found = withValue({ $0.range(of: dataToFind, options: mask, in: window) }) else {
            return NSRange(location: NSNotFound, length: 0)
        }
        return NSRange(location: found.lowerBound, length: found.count)
    }

    // Equality, hash, copying

    @objc(isEqualToData:)
    open func isEqual(to other: Data) -> Bool {
        let length = self.length
        return other.count == length && (length == 0 || other.withUnsafeBytes { memcmp(bytes, $0.baseAddress!, length) == 0 })
    }

    /// Equal to any NSData, of either class, or Data with the same bytes (Data.md, N16).
    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSData else {
            return false
        }
        if other === self {
            return true
        }
        let length = self.length
        return other.length == length && (length == 0 || memcmp(bytes, other.bytes, length) == 0)
    }

    /// The ELF hash of at most the first 80 bytes, without the length (Data.md, N17).
    open override var hash: Int {
        var hash: UInt32 = 0
        for byte in UnsafeRawBufferPointer(start: length == 0 ? nil : bytes, count: Swift.min(length, 80)) {
            hash = (hash << 4) &+ UInt32(byte)
            let high = hash & 0xF000_0000
            hash ^= high >> 24
            hash &= ~high
        }
        return Int(hash)
    }

    /// An immutable object is its own copy.
    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any {
        self
    }

    @objc(mutableCopyWithZone:)
    open func mutableCopy(with zone: NSZone? = nil) -> Any {
        NSMutableData(bytes: length == 0 ? nil : bytes, length: length)
    }

    // Base64

    @objc(base64EncodedStringWithOptions:)
    open func base64EncodedString(options: NSData.Base64EncodingOptions = []) -> String {
        withValue { $0.base64EncodedString(options: NSData.lineOptions(options)) }
    }

    @objc(base64EncodedDataWithOptions:)
    open func base64EncodedData(options: NSData.Base64EncodingOptions = []) -> Data {
        withValue { $0.base64EncodedData(options: NSData.lineOptions(options)) }
    }

    // Writing

    @objc(writeToFile:atomically:)
    open func write(toFile path: String, atomically useAuxiliaryFile: Bool) -> Bool {
        (try? write(toFile: path, options: useAuxiliaryFile ? .atomic : [])) != nil
    }

    @objc(writeToFile:options:error:)
    open func write(toFile path: String, options writeOptionsMask: NSData.WritingOptions = []) throws {
        NSData.requireCombinable(writeOptionsMask, "NSData.write(toFile:options:)")
        try withValue { try $0._write(toFile: path, options: writeOptionsMask) }
    }

    open func write(to url: URL, atomically: Bool) -> Bool {
        (try? write(to: url, options: atomically ? .atomic : [])) != nil
    }

    open func write(to url: URL, options writeOptionsMask: NSData.WritingOptions = []) throws {
        NSData.requireCombinable(writeOptionsMask, "NSData.write(to:options:)")
        try withValue { try $0.write(to: url, options: writeOptionsMask) }
    }

    private static func requireCombinable(_ options: NSData.WritingOptions, _ member: StaticString) {
        requireArgument(!options.contains(.atomic) || !options.contains(.withoutOverwriting),
                     "\(member): .atomic and .withoutOverwriting cannot be combined")
    }
}

extension NSData {
    public typealias ReadingOptions = Data.ReadingOptions
    public typealias WritingOptions = Data.WritingOptions
    public typealias Base64EncodingOptions = Data.Base64EncodingOptions
    public typealias Base64DecodingOptions = Data.Base64DecodingOptions
    public typealias SearchOptions = Data.SearchOptions
}

extension NSData: _HasCustomAnyHashableRepresentation {
    /// An NSData as a key is the Data it converts to, as in the overlay.
    @nonobjc
    public func _toCustomAnyHashable() -> AnyHashable? {
        AnyHashable(Data._unconditionallyBridgeFromObjectiveC(self))
    }
}

/// Its primitives are `length` with its setter and `mutableBytes`; every other member is made of
/// them (memo, D2), so that a subclass that overrides them has the rest.
@objc(NSMutableData)
open class NSMutableData: NSData {
    /// The bytes the allocation has room for.
    private var capacity = 0

    /// The capacity is a hint (memo, D7): what cannot be had now is taken when it is needed.
    @objc(initWithCapacity:)
    public init?(capacity: Int) {
        requireArgument(capacity >= 0, "NSMutableData.init(capacity:): the capacity is negative")
        super.init()
        if capacity > 0, let allocation = malloc(capacity) {
            contents = allocation
            self.capacity = capacity
        }
    }

    /// Nil when there is no memory for that many bytes.
    @objc(initWithLength:)
    public init?(length: Int) {
        requireArgument(length >= 0, "NSMutableData.init(length:): the length is negative")
        super.init()
        guard let allocation = calloc(Swift.max(length, 1), 1) else {
            return nil
        }
        contents = allocation
        capacity = Swift.max(length, 1)
        storedLength = length
    }

    // The initializers of NSData, which a class with designated initializers of its own does not
    // inherit by itself.

    public override init() {
        super.init()
    }

    @objc(initWithBytes:length:)
    public override init(bytes: UnsafeRawPointer?, length: Int) {
        super.init(bytes: bytes, length: length)
    }

    @objc(initWithBytesNoCopy:length:)
    public override init(bytesNoCopy bytes: UnsafeMutableRawPointer, length: Int) {
        super.init(bytesNoCopy: bytes, length: length)
    }

    @objc(initWithBytesNoCopy:length:freeWhenDone:)
    public override init(bytesNoCopy bytes: UnsafeMutableRawPointer, length: Int, freeWhenDone b: Bool) {
        super.init(bytesNoCopy: bytes, length: length, freeWhenDone: b)
    }

    public override init(bytesNoCopy bytes: UnsafeMutableRawPointer, length: Int, deallocator: ((UnsafeMutableRawPointer, Int) -> Void)? = nil) {
        super.init(bytesNoCopy: bytes, length: length, deallocator: deallocator)
    }

    @objc(initWithData:)
    public override init(data: Data) {
        super.init(data: data)
    }

    @objc(initWithContentsOfFile:)
    public override init?(contentsOfFile path: String) {
        super.init(contentsOfFile: path)
    }

    @objc(initWithContentsOfFile:options:error:)
    public override init(contentsOfFile path: String, options readOptionsMask: NSData.ReadingOptions = []) throws {
        try super.init(contentsOfFile: path, options: readOptionsMask)
    }

    public override init?(contentsOf url: URL) {
        super.init(contentsOf: url)
    }

    public override init(contentsOf url: URL, options readOptionsMask: NSData.ReadingOptions = []) throws {
        try super.init(contentsOf: url, options: readOptionsMask)
    }

    @available(iOS, introduced: 2.0, deprecated: 8.0, message: "Use init(contentsOfFile:options:) with .mappedIfSafe")
    @objc(initWithContentsOfMappedFile:)
    public override init?(contentsOfMappedFile path: String) {
        super.init(contentsOfMappedFile: path)
    }

    @objc(initWithBase64EncodedString:options:)
    public override init?(base64Encoded base64String: String, options: NSData.Base64DecodingOptions = []) {
        super.init(base64Encoded: base64String, options: options)
    }

    @objc(initWithBase64EncodedData:options:)
    public override init?(base64Encoded base64Data: Data, options: NSData.Base64DecodingOptions = []) {
        super.init(base64Encoded: base64Data, options: options)
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    /// Bytes added are zero, those cut off and added again among them.
    @objc(length)
    open override var length: Int {
        get {
            storedLength
        }
        set {
            requireArgument(newValue >= 0, "NSMutableData.length: the length is negative")
            if newValue > storedLength {
                reserve(newValue)
                memset(contents! + storedLength, 0, newValue - storedLength)
            }
            storedLength = newValue
        }
    }

    /// An empty mutable object has an allocation, so its pointer is not null (Data.md, N1).
    @objc(mutableBytes)
    open var mutableBytes: UnsafeMutableRawPointer {
        reserve(1)
        return contents!
    }

    @objc(bytes)
    open override var bytes: UnsafeRawPointer {
        UnsafeRawPointer(mutableBytes)
    }

    /// Makes room for `needed` bytes, growing by half so that a run of appends stays linear.
    private func reserve(_ needed: Int) {
        let held = Swift.max(capacity, storedLength)
        guard needed > held || contents == nil else {
            return
        }
        let wanted = Swift.max(needed, held.addingReportingOverflow(held / 2).partialValue)
        for size in [wanted, needed] {
            if let grown = realloc(contents, size) {
                contents = grown
                capacity = size
                return
            }
        }
        fatalError("NSMutableData: out of memory for \(needed) bytes")
    }

    /// Puts `added` bytes from `source`, or zeros without one, in place of the `removed` bytes at
    /// `location`, which the callers keep inside the contents. The source may lie in the contents.
    private func replace(at location: Int, removing removed: Int, with source: UnsafeRawPointer?, count added: Int) {
        let old = length
        let (total, overflow) = (old - removed).addingReportingOverflow(added)
        requireArgument(!overflow, "NSMutableData: the length of the data is too large")
        var source = source
        var staged: UnsafeMutableRawPointer?
        defer { free(staged) }
        if let given = source, added > 0, old > 0, given < bytes + old, given + added > bytes {
            staged = malloc(added)
            guard let staged else {
                fatalError("NSMutableData: out of memory for \(added) bytes")
            }
            staged.copyMemory(from: given, byteCount: added)
            source = UnsafeRawPointer(staged)
        }
        if total > old {
            length = total
        }
        if total > 0 {
            let place = mutableBytes + location
            let tail = old - location - removed
            if tail > 0 && added != removed {
                memmove(place + added, place + removed, tail)
            }
            if let source, added > 0 {
                place.copyMemory(from: source, byteCount: added)
            } else if added > 0 {
                memset(place, 0, added)
            }
        }
        if total < old {
            length = total
        }
    }

    /// How many bytes of the range are in the contents; a location past the end ends the process,
    /// the exception the pages name.
    private func held(_ range: NSRange, _ member: StaticString) -> Int {
        let length = self.length
        guard range.location >= 0, range.length >= 0, range.location <= length else {
            fatalError("NSRangeException: \(member): range {\(range.location), \(range.length)} exceeds data length \(length)")
        }
        return Swift.min(range.length, length - range.location)
    }

    @objc(appendBytes:length:)
    open func append(_ bytes: UnsafeRawPointer, length: Int) {
        requireArgument(length >= 0, "NSMutableData.append(_:length:): the length is negative")
        replace(at: self.length, removing: 0, with: bytes, count: length)
    }

    @objc(appendData:)
    open func append(_ other: Data) {
        other.withUnsafeBytes { replace(at: length, removing: 0, with: $0.baseAddress, count: $0.count) }
    }

    @objc(increaseLengthBy:)
    open func increaseLength(by extraLength: Int) {
        requireArgument(extraLength >= 0, "NSMutableData.increaseLength(by:): the extra length is negative")
        replace(at: length, removing: 0, with: nil, count: extraLength)
    }

    /// A range that ends past the end lengthens the object.
    @objc(replaceBytesInRange:withBytes:)
    open func replaceBytes(in range: NSRange, withBytes bytes: UnsafeRawPointer) {
        let removed = held(range, "NSMutableData.replaceBytes(in:withBytes:)")
        replace(at: range.location, removing: removed, with: bytes, count: range.length)
    }

    /// Without a buffer the bytes put in are zeros (memo, M5).
    @objc(replaceBytesInRange:withBytes:length:)
    open func replaceBytes(in range: NSRange, withBytes replacementBytes: UnsafeRawPointer?, length replacementLength: Int) {
        requireArgument(replacementLength >= 0, "NSMutableData.replaceBytes(in:withBytes:length:): the length is negative")
        let removed = held(range, "NSMutableData.replaceBytes(in:withBytes:length:)")
        replace(at: range.location, removing: removed, with: replacementBytes, count: replacementLength)
    }

    /// A range that ends past the end lengthens the object.
    @objc(resetBytesInRange:)
    open func resetBytes(in range: NSRange) {
        let removed = held(range, "NSMutableData.resetBytes(in:)")
        replace(at: range.location, removing: removed, with: nil, count: range.length)
    }

    @objc(setData:)
    open func setData(_ data: Data) {
        data.withUnsafeBytes { replace(at: 0, removing: length, with: $0.baseAddress, count: $0.count) }
    }

    /// A copy of a mutable object is an immutable one with its own bytes.
    @objc(copyWithZone:)
    open override func copy(with zone: NSZone? = nil) -> Any {
        NSData(bytes: length == 0 ? nil : bytes, length: length)
    }
}

/// The object a Data that is not held inline converts to: it holds the value, and with it the
/// value's storage, and answers with the bytes of the value's range (Data+Bridging.swift).
internal final class __NSSwiftData: NSData {
    let value: Data
    let storage: Data._BridgedStorage

    init(value: Data, storage: Data._BridgedStorage) {
        self.value = value
        self.storage = storage
        super.init()
    }

    required init?(coder: NSCoder) {
        nashiUnimplemented("NSData.init(coder:)")
    }

    override var length: Int {
        storage.range.count
    }

    override var bytes: UnsafeRawPointer {
        storage.base!.advanced(by: storage.range.lowerBound)
    }

    /// Itself, unless the storage was made with the deallocator `.none`.
    override func copy(with zone: NSZone? = nil) -> Any {
        storage.copyWillRetain ? self : NSData(bytes: bytes, length: length)
    }
}

extension Data.Deallocator {
    /// The memory of the Mach virtual-memory calls, which the target does not have: the value
    /// exists, and giving memory back with it is not implemented.
    public static var virtualMemory: Data.Deallocator {
        .custom { _, _ in
            nashiUnimplemented("Data.Deallocator.virtualMemory")
        }
    }
}

extension Data: ReferenceConvertible {
    public typealias ReferenceType = NSData

    /// Holds a copy of the reference (its `copy()`), whose bytes the value reads until a change
    /// copies them.
    public init(referencing reference: __shared NSData) {
        let held = reference.copy() as! NSData
        let length = held.length
        guard length > 0 else {
            self.init()
            return
        }
        self.init(_referencing: held.bytes, count: length, owner: held)
    }
}

extension Data: _ObjectiveCBridgeable {
    /// Shared by every empty value, as the framework's empty NSData is.
    private static let emptyReference = NSData()

    public func _bridgeToObjectiveC() -> NSData {
        if isEmpty {
            return Data.emptyReference
        }
        if let storage = _bridgedStorage {
            return __NSSwiftData(value: self, storage: storage)
        }
        return withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
    }

    /// The object of a value takes the value back when its range starts at 0 and a copy of the
    /// bytes otherwise, so that the result starts at index 0; any other object is referenced.
    public static func _forceBridgeFromObjectiveC(_ input: NSData, result: inout Data?) {
        if let swift = input as? __NSSwiftData {
            result = swift.storage.range.lowerBound == 0 ? swift.value : Data(swift.value)
        } else {
            result = Data(referencing: input)
        }
    }

    /// Every NSData is a Data, so the conversion never fails.
    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ input: NSData, result: inout Data?) -> Bool {
        _forceBridgeFromObjectiveC(input, result: &result)
        return true
    }

    /// `source` is nil only where Objective-C returned nil against its declaration; the overlay
    /// answers with the empty value.
    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSData?) -> Data {
        guard let source else {
            return Data()
        }
        var result: Data?
        _forceBridgeFromObjectiveC(source, result: &result)
        return result!
    }
}
