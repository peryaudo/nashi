// SPDX-License-Identifier: Apache-2.0
// The classes NSData and NSMutableData and the deallocator `virtualMemory`. The members are those of
// https://developer.apple.com/documentation/foundation/nsdata,
// https://developer.apple.com/documentation/foundation/nsmutabledata and the pages of the
// members, with the selectors of the Objective-C side of the same pages; they answer as
// docs/spec/Foundation/ValueClasses.md records (below "memo") and docs/spec/Foundation/Data.md.
// include/Foundation/NSData.h declares the classes and their selectors. What reads, writes, searches and
// encodes is the value type's. `description` and `debugDescription` are added in DataSupport.m.
// The object a Data converts to and the value taken back from it are in
// ThirdParty/swift-foundation/Sources/Foundation/DataReference.swift; the conformance to
// _ObjectiveCBridgeable, which uses both, and `init(referencing:)` are in
// ThirdParty/swift-overlay/Sources/Foundation/DataBridging.swift.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

/// Ends the process where the caller broke what a member asks of its arguments, in every build.
private func requireArgument(_ holds: Bool, _ message: @autoclosure () -> String) {
    if !holds {
        fatalError(message())
    }
}

extension NSData: NSSecureCoding {}

@objc @implementation
extension NSData {
    /// Who gives the bytes back when the object goes.
    fileprivate enum Holder {
        case allocation
        case caller
        case deallocator((UnsafeMutableRawPointer, Int) -> Void)
        case value(Data)
    }

    /// The bytes; nil while the object has none. A mutable object's are always its own allocation.
    fileprivate final var contents: UnsafeMutableRawPointer?
    fileprivate final var storedLength = 0
    fileprivate final var holder = Holder.allocation
    /// The bytes a mutable object's allocation has room for.
    fileprivate final var capacity = 0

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
    public class func dataWithContentsOfMappedFile(_ path: String) -> Any? {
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

    @objc(encodeWithCoder:)
    public func encode(with coder: NSCoder) {
        let snapshot = self as Data
        guard coder.allowsKeyedCoding else {
            coder.encode(snapshot)
            return
        }
        // NSIndexSet R6 and ValueClasses R2 distinguish the archive field and custom key.
        let key = coder is NSKeyedArchiver ? "NS.data" : "NS.bytes"
        snapshot.withUnsafeBytes { buffer in
            if let bytes = buffer.bindMemory(to: UInt8.self).baseAddress {
                coder.encodeBytes(bytes, length: buffer.count, forKey: key)
            } else {
                // A nil pointer encodes a nil reference.
                var empty: UInt8 = 0
                coder.encodeBytes(&empty, length: 0, forKey: key)
            }
        }
    }

    /// True for both classes (docs/spec/Foundation/ValueClasses.md, R1).
    public class var supportsSecureCoding: Bool {
        true
    }

    /// NSCoding.md Y16, Y18. Copies the bytes before calling the coder again.
    fileprivate final func decode(_ coder: NSCoder) -> Bool {
        guard coder.allowsKeyedCoding else {
            guard let data = coder.decodeData(), coder.error == nil else { return false }
            keep(data)
            return true
        }
        var length = 0
        let inline = coder.containsValue(forKey: "NS.data")
        let bytes = coder.decodeBytes(forKey: inline ? "NS.data" : "NS.bytes", returnedLength: &length)
        guard length >= 0, bytes != nil || length == 0, coder.error == nil else { return false }
        keepCopy(of: bytes, length)
        if !inline { _ = coder.decodeBool(forKey: "NS.zeroing") }
        return coder.error == nil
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

    private final func keepCopy(of bytes: UnsafeRawPointer?, _ length: Int) {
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
    private final func take(_ bytes: UnsafeMutableRawPointer, _ length: Int, _ holder: Holder) {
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
    private final func keep(_ data: Data) {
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
    fileprivate final func withValue<Result>(_ body: (Data) throws -> Result) rethrows -> Result {
        let length = self.length
        guard length > 0 else {
            return try body(Data())
        }
        return try body(Data(bytesNoCopy: UnsafeMutableRawPointer(mutating: bytes), count: length, deallocator: .none))
    }

    /// Ends the process for a range that is not inside the bytes, the exception the pages name.
    private final func requireInside(_ range: NSRange, _ member: StaticString) {
        let length = self.length
        guard range.location >= 0, range.length >= 0, range.location <= length, range.length <= length - range.location else {
            fatalError("NSRangeException: \(member): range {\(range.location), \(range.length)} exceeds data length \(length)")
        }
    }

    @available(iOS, introduced: 2.0, deprecated: 8.0, message: "Use getBytes(_:length:) instead")
    @objc(getBytes:)
    public func getBytes(_ buffer: UnsafeMutableRawPointer) {
        getBytes(buffer, length: length)
    }

    @objc(getBytes:length:)
    public func getBytes(_ buffer: UnsafeMutableRawPointer, length: Int) {
        requireArgument(length >= 0, "NSData.getBytes(_:length:): the length is negative")
        let copied = Swift.min(length, self.length)
        if copied > 0 {
            buffer.copyMemory(from: bytes, byteCount: copied)
        }
    }

    @objc(getBytes:range:)
    public func getBytes(_ buffer: UnsafeMutableRawPointer, range: NSRange) {
        requireInside(range, "NSData.getBytes(_:range:)")
        if range.length > 0 {
            buffer.copyMemory(from: bytes + range.location, byteCount: range.length)
        }
    }

    @objc(subdataWithRange:)
    public func subdata(with range: NSRange) -> Data {
        requireInside(range, "NSData.subdata(with:)")
        return range.length == 0 ? Data() : Data(bytes: bytes + range.location, count: range.length)
    }

    /// The location counts from the start of the data, not of the search range (memo, G9).
    @objc(rangeOfData:options:range:)
    public func range(of dataToFind: Data, options mask: NSData.SearchOptions = [], in searchRange: NSRange) -> NSRange {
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
    public func isEqual(to other: Data) -> Bool {
        let length = self.length
        return other.count == length && (length == 0 || other.withUnsafeBytes { memcmp(bytes, $0.baseAddress!, length) == 0 })
    }

    /// Equal to any NSData, of either class, or Data with the same bytes (Data.md, N16).
    public override func isEqual(_ object: Any?) -> Bool {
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
    public func copy(with zone: NSZone? = nil) -> Any {
        self
    }

    @objc(mutableCopyWithZone:)
    public func mutableCopy(with zone: NSZone? = nil) -> Any {
        NSMutableData(bytes: length == 0 ? nil : bytes, length: length)
    }

    // Base64

    @objc(base64EncodedStringWithOptions:)
    public func base64EncodedString(options: NSData.Base64EncodingOptions = []) -> String {
        withValue { $0.base64EncodedString(options: NSData.lineOptions(options)) }
    }

    @objc(base64EncodedDataWithOptions:)
    public func base64EncodedData(options: NSData.Base64EncodingOptions = []) -> Data {
        withValue { $0.base64EncodedData(options: NSData.lineOptions(options)) }
    }

    // Writing

    @objc(writeToFile:atomically:)
    public func write(toFile path: String, atomically useAuxiliaryFile: Bool) -> Bool {
        (try? write(toFile: path, options: useAuxiliaryFile ? .atomic : [])) != nil
    }

    @objc(writeToFile:options:error:)
    public func write(toFile path: String, options writeOptionsMask: NSData.WritingOptions = []) throws {
        NSData.requireCombinable(writeOptionsMask, "NSData.write(toFile:options:)")
        try withValue { try $0._write(toFile: path, options: writeOptionsMask) }
    }

    fileprivate static func requireCombinable(_ options: NSData.WritingOptions, _ member: StaticString) {
        requireArgument(!options.contains(.atomic) || !options.contains(.withoutOverwriting),
                     "\(member): .atomic and .withoutOverwriting cannot be combined")
    }
}

// The members without a selector: a URL has no class to stand for it in Objective-C here, and
// these take a block or a URL.
extension NSData {
    public convenience init?(contentsOf url: URL) {
        guard let data = try? Data(contentsOf: url) else {
            return nil
        }
        self.init(data: data)
    }

    public convenience init(contentsOf url: URL, options readOptionsMask: NSData.ReadingOptions = []) throws {
        self.init(data: try Data(contentsOf: url, options: readOptionsMask))
    }

    /// The bytes lie in one region, so the block is called once, for an empty object too (memo, G5).
    public func enumerateBytes(_ block: (UnsafeRawPointer, NSRange, UnsafeMutablePointer<ObjCBool>) -> Void) {
        var stop = ObjCBool(false)
        block(bytes, NSRange(location: 0, length: length), &stop)
    }

    public func write(to url: URL, atomically: Bool) -> Bool {
        (try? write(to: url, options: atomically ? .atomic : [])) != nil
    }

    public func write(to url: URL, options writeOptionsMask: NSData.WritingOptions = []) throws {
        NSData.requireCombinable(writeOptionsMask, "NSData.write(to:options:)")
        try withValue { try $0.write(to: url, options: writeOptionsMask) }
    }
}

extension NSData {
    public typealias ReadingOptions = Data.ReadingOptions
    public typealias WritingOptions = Data.WritingOptions
    public typealias Base64EncodingOptions = Data.Base64EncodingOptions
    public typealias Base64DecodingOptions = Data.Base64DecodingOptions
    public typealias SearchOptions = Data.SearchOptions
}

/// `-initWithCoder:` of DataSupport.m, which is in Objective-C for the reason `-init` is: false
/// when nothing could be read.
@_cdecl("_NashiDataDecode")
internal func decode(_ data: NSData, _ coder: NSCoder) -> Bool {
    data.decode(coder)
}

/// What `-init` of DataSupport.m gives a new object: an override of `init()` in Swift would be
/// found twice by a subclass of NSMutableData.
@_cdecl("_NashiDataSetUp")
internal func setUp(_ data: NSData) {
    data.holder = .allocation
}

// NSMutableData. DataSupport.m implements its selectors, so that it inherits the initializers of
// NSData as a class of Objective-C does, and calls these. Its primitives are `length` with its
// setter and `mutableBytes`; every other member is made of them (memo, D2), so that a subclass
// that overrides them has the rest.

extension NSMutableData {
    /// Makes room for `needed` bytes, growing by half so that a run of appends stays linear.
    fileprivate func reserve(_ needed: Int) {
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
    fileprivate func replace(at location: Int, removing removed: Int, with source: UnsafeRawPointer?, count added: Int) {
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
    fileprivate func held(_ range: NSRange, _ member: StaticString) -> Int {
        let length = self.length
        guard range.location >= 0, range.length >= 0, range.location <= length else {
            fatalError("NSRangeException: \(member): range {\(range.location), \(range.length)} exceeds data length \(length)")
        }
        return Swift.min(range.length, length - range.location)
    }
}

/// The capacity is a hint (memo, D7): what cannot be had now is taken when it is needed.
@_cdecl("_NashiDataReserveHint")
internal func reserveHint(_ data: NSMutableData, _ capacity: Int) {
    requireArgument(capacity >= 0, "NSMutableData.init(capacity:): the capacity is negative")
    if capacity > 0, let allocation = malloc(capacity) {
        data.contents = allocation
        data.capacity = capacity
    }
}

/// False when there is no memory for that many bytes.
@_cdecl("_NashiDataZeroFill")
internal func zeroFill(_ data: NSMutableData, _ length: Int) -> Bool {
    requireArgument(length >= 0, "NSMutableData.init(length:): the length is negative")
    guard let allocation = calloc(Swift.max(length, 1), 1) else {
        return false
    }
    data.contents = allocation
    data.capacity = Swift.max(length, 1)
    data.storedLength = length
    return true
}

/// Bytes added are zero, those cut off and added again among them.
@_cdecl("_NashiDataSetLength")
internal func setLength(_ data: NSMutableData, _ length: Int) {
    requireArgument(length >= 0, "NSMutableData.length: the length is negative")
    if length > data.storedLength {
        data.reserve(length)
        memset(data.contents! + data.storedLength, 0, length - data.storedLength)
    }
    data.storedLength = length
}

/// An empty mutable object has an allocation, so its pointer is not null (Data.md, N1).
@_cdecl("_NashiDataMutableBytes")
internal func mutableBytes(_ data: NSMutableData) -> UnsafeMutableRawPointer {
    data.reserve(1)
    return data.contents!
}

@_cdecl("_NashiDataAppend")
internal func append(_ data: NSMutableData, _ bytes: UnsafeRawPointer, _ length: Int) {
    requireArgument(length >= 0, "NSMutableData.append(_:length:): the length is negative")
    data.replace(at: data.length, removing: 0, with: bytes, count: length)
}

@_cdecl("_NashiDataAppendData")
internal func appendData(_ data: NSMutableData, _ other: NSData) {
    data.replace(at: data.length, removing: 0, with: other.length == 0 ? nil : other.bytes, count: other.length)
}

@_cdecl("_NashiDataIncreaseLength")
internal func increaseLength(_ data: NSMutableData, _ extraLength: Int) {
    requireArgument(extraLength >= 0, "NSMutableData.increaseLength(by:): the extra length is negative")
    data.replace(at: data.length, removing: 0, with: nil, count: extraLength)
}

/// A range that ends past the end lengthens the object.
@_cdecl("_NashiDataReplaceRange")
internal func replaceRange(_ data: NSMutableData, _ location: Int, _ length: Int, _ bytes: UnsafeRawPointer) {
    let range = NSRange(location: location, length: length)
    let removed = data.held(range, "NSMutableData.replaceBytes(in:withBytes:)")
    data.replace(at: location, removing: removed, with: bytes, count: length)
}

/// Without a buffer the bytes put in are zeros (memo, M5).
@_cdecl("_NashiDataReplaceRangeWithLength")
internal func replaceRange(_ data: NSMutableData, _ location: Int, _ length: Int, _ bytes: UnsafeRawPointer?, _ count: Int) {
    requireArgument(count >= 0, "NSMutableData.replaceBytes(in:withBytes:length:): the length is negative")
    let range = NSRange(location: location, length: length)
    let removed = data.held(range, "NSMutableData.replaceBytes(in:withBytes:length:)")
    data.replace(at: location, removing: removed, with: bytes, count: count)
}

/// A range that ends past the end lengthens the object.
@_cdecl("_NashiDataResetRange")
internal func resetRange(_ data: NSMutableData, _ location: Int, _ length: Int) {
    let range = NSRange(location: location, length: length)
    let removed = data.held(range, "NSMutableData.resetBytes(in:)")
    data.replace(at: location, removing: removed, with: nil, count: length)
}

@_cdecl("_NashiDataSet")
internal func setData(_ data: NSMutableData, _ other: NSData) {
    data.replace(at: 0, removing: data.length, with: other.length == 0 ? nil : other.bytes, count: other.length)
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
