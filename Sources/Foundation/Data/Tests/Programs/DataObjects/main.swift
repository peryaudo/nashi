// SPDX-License-Identifier: Apache-2.0
// The program DataObjects: what the probes of Foundation/ValueClasses do not observe of NSData and
// NSMutableData on the Nashi target (docs/spec/Foundation/ValueClasses.md): the changing and
// searching members at inputs the oracle did not record, against plain models; who holds and
// gives back the bytes; the file members, whose probes need functions of Foundation the target
// lacks; the selectors; a subclass that overrides the primitives; and the choices the memo names
// under "Not probed". Without an argument it prints one line for every check that fails and,
// last, the number of checks made, which the test states. With an argument it reaches the call
// the argument names and must not come back.

import Foundation

nonisolated(unsafe) var checks = 0

func check(_ holds: Bool, _ what: @autoclosure () -> String, line: Int = #line) {
    checks += 1
    if !holds {
        print("main.swift:\(line): \(what())")
    }
}

func same<T: Equatable>(_ got: T, _ expected: T, _ what: @autoclosure () -> String, line: Int = #line) {
    check(got == expected, "\(what()): got \(got), not \(expected)", line: line)
}

func R(_ location: Int, _ length: Int) -> NSRange {
    NSRange(location: location, length: length)
}

func immutable(_ bytes: [UInt8]) -> NSData {
    bytes.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

func mutable(_ bytes: [UInt8]) -> NSMutableData {
    bytes.withUnsafeBytes { NSMutableData(bytes: $0.baseAddress, length: $0.count) }
}

func bytes(_ data: NSData) -> [UInt8] {
    var buffer = [UInt8](repeating: 0, count: data.length)
    buffer.withUnsafeMutableBytes { buffer in
        if let base = buffer.baseAddress {
            data.getBytes(base, length: buffer.count)
        }
    }
    return buffer
}

func allocated(_ bytes: [UInt8]) -> UnsafeMutableRawPointer {
    let buffer = malloc(max(bytes.count, 1))!
    bytes.withUnsafeBytes { buffer.copyMemory(from: $0.baseAddress!, byteCount: $0.count) }
    return buffer
}

/// A sequence of numbers that is the same in every run.
struct Numbers {
    var state: UInt64 = 0x9E37_79B9_7F4A_7C15
    mutating func next(_ bound: Int) -> Int {
        state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
        return Int((state >> 33) % UInt64(bound))
    }
    mutating func bytes(_ count: Int, below bound: Int = 256) -> [UInt8] {
        (0..<count).map { _ in UInt8(next(bound)) }
    }
}

/// Holds its bytes in an array of its own and overrides the primitives alone.
final class Counted: NSMutableData {
    private var held = UnsafeMutableRawPointer.allocate(byteCount: 4096, alignment: 8)
    private var used = 0
    var sets = 0

    override var length: Int {
        get { used }
        set {
            sets += 1
            if newValue > used { memset(held + used, 0, newValue - used) }
            used = newValue
        }
    }

    override var mutableBytes: UnsafeMutableRawPointer { held }

    deinit { held.deallocate() }
}

/// Its designated initializers end in those the page of NSMutableData declares.
final class Tagged: NSMutableData {
    let tag: String

    init?(tag: String, capacity: Int) {
        self.tag = tag
        super.init(capacity: capacity)
    }

    init?(tag: String, length: Int) {
        self.tag = tag
        super.init(length: length)
    }

    required init?(coder: NSCoder) {
        nil
    }
}

/// Without initializers of its own it has every one of NSMutableData.
final class Plain: NSMutableData {
    let tag = "plain"
}

/// Reaches the deprecated initializer without the compiler's warning.
protocol Mapping {
    init?(contentsOfMappedFile path: String)
}

extension Plain: Mapping {}

func mapped<Mapped: Mapping>(_ type: Mapped.Type, _ path: String) -> Mapped? {
    Mapped(contentsOfMappedFile: path)
}

if CommandLine.arguments.count > 1 {
    let data = immutable([1, 2, 3, 4, 5]), changed = mutable([1, 2, 3, 4, 5])
    let buffer = malloc(64)!
    switch CommandLine.arguments[1] {
    case "subdata-past-end": _ = data.subdata(with: R(4, 2))
    case "subdata-location-past-end": _ = data.subdata(with: R(6, 0))
    case "subdata-overflow": _ = data.subdata(with: R(1, Int.max))
    case "subdata-negative": _ = data.subdata(with: R(-1, 2))
    case "get-range-past-end": data.getBytes(buffer, range: R(4, 2))
    case "range-of-past-end": _ = data.range(of: Data([1]), in: R(4, 2))
    case "subscript-at-end": _ = data[5]
    case "replace-location-past-end": changed.replaceBytes(in: R(6, 0), withBytes: buffer)
    case "replace-length-location-past-end": changed.replaceBytes(in: R(6, 0), withBytes: buffer, length: 1)
    case "reset-location-past-end": changed.resetBytes(in: R(6, 1))
    case "capacity-negative": _ = NSMutableData(capacity: -1)
    case "increase-negative": changed.increaseLength(by: -1)
    case "init-length-negative": _ = NSMutableData(length: -1)
    case "set-length-negative": changed.length = -1
    case "atomic-without-overwriting": try data.write(toFile: "/nonexistent/file", options: [.atomic, .withoutOverwriting])
    case "url-atomic-without-overwriting": try data.write(to: URL(fileURLWithPath: "/nonexistent/file"), options: [.atomic, .withoutOverwriting])
    case "init-coder": _ = NSData(coder: NSCoder())
    case "mutable-init-coder": _ = NSMutableData(coder: NSCoder())
    case "encode-with": data.encode(with: NSCoder())
    default: print("no such case")
    }
    print("came back")
    exit(0)
}

// ValueClasses R2 and NSCoding Y18. Record both directions independently.
final class DataCoder: NSCoder {
    var calls: [String] = []
    var value: Data?
    override func encode(_ data: Data) {
        calls.append("encode")
        value = data
    }
    override func decodeData() -> Data? {
        calls.append("decode")
        return value
    }
}

final class KeyedBytes: NSCoder {
    override var allowsKeyedCoding: Bool { true }
    var calls: [String] = []
    var payload: [UInt8] = []
    let buffer = UnsafeMutablePointer<UInt8>.allocate(capacity: 3)
    deinit { buffer.deallocate() }

    override func encodeBytes(_ bytes: UnsafePointer<UInt8>?, length: Int, forKey key: String) {
        calls.append("encode " + key)
        payload = Array(UnsafeBufferPointer(start: bytes, count: length))
    }
    override func containsValue(forKey key: String) -> Bool {
        calls.append("contains " + key)
        return key == "NS.bytes"
    }
    override func decodeBytes(forKey key: String, returnedLength length: UnsafeMutablePointer<Int>?) -> UnsafePointer<UInt8>? {
        calls.append("decode " + key)
        precondition(payload.count <= 3)
        for (i, value) in payload.enumerated() { buffer[i] = value }
        length?.pointee = payload.count
        return UnsafePointer(buffer)
    }
    override func decodeBool(forKey key: String) -> Bool {
        calls.append("bool " + key)
        return false
    }
}

do {
    let missing = DataCoder()
    check(NSData(coder: missing) == nil && missing.error == nil && missing.calls == ["decode"], "missing unkeyed data")
    for payload: [UInt8] in [[], [7, 0, 255]] {
        let source = mutable(payload)
        for object in [immutable(payload), source] {
            let keyed = KeyedBytes()
            object.encode(with: keyed)
            check(keyed.calls == ["encode NS.bytes"] && keyed.payload == payload, "keyed bytes")
            let decoded = type(of: object).init(coder: keyed)
            check(decoded.map(bytes) == payload && (decoded is NSMutableData) == (object is NSMutableData) &&
                  keyed.calls == ["encode NS.bytes", "contains NS.data", "decode NS.bytes", "bool NS.zeroing"], "keyed reads")
            let coder = DataCoder()
            object.encode(with: coder)
            let restored = type(of: object).init(coder: coder)
            check(restored.map(bytes) == payload && (restored is NSMutableData) == (object is NSMutableData) &&
                  coder.calls == ["encode", "decode"], "unkeyed data")
        }
        let archive = try NSKeyedArchiver.archivedData(withRootObject: source, requiringSecureCoding: true)
        source.length = 0
        let restored = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSMutableData.self, from: archive)
        check(restored.map(bytes) == payload, "archive snapshot")
        restored?.append(Data([1]))
        check(restored.map(bytes) == payload + [1] && source.length == 0, "decoded storage is independently mutable")
    }
}

// The changing members against an array of bytes.
do {
    var numbers = Numbers()
    let data = NSMutableData()
    var model: [UInt8] = []
    for step in 0..<3000 {
        let location = numbers.next(model.count + 1)
        let inside = numbers.next(model.count - location + 1)
        let new = numbers.bytes(1 + numbers.next(12))
        let what: String
        switch numbers.next(model.count > 400 ? 2 : 9) {
        case 0:
            let length = numbers.next(model.count + 1)
            data.length = length
            model.removeLast(model.count - length)
            what = "length = \(length)"
        case 1:
            data.replaceBytes(in: R(location, inside), withBytes: nil, length: 0)
            model.removeSubrange(location..<(location + inside))
            what = "delete"
        case 2:
            data.append(new, length: new.count)
            model += new
            what = "append"
        case 3:
            data.append(Data(new))
            model += new
            what = "append(Data)"
        case 4:
            data.replaceBytes(in: R(location, inside), withBytes: new, length: new.count)
            model.replaceSubrange(location..<(location + inside), with: new)
            what = "replace with another length"
        case 5:
            data.replaceBytes(in: R(location, new.count), withBytes: new)
            model.replaceSubrange(location..<min(location + new.count, model.count), with: new)
            what = "replace"
        case 6:
            data.resetBytes(in: R(location, new.count))
            model.replaceSubrange(location..<min(location + new.count, model.count), with: [UInt8](repeating: 0, count: new.count))
            what = "reset"
        case 7:
            data.increaseLength(by: new.count)
            model += [UInt8](repeating: 0, count: new.count)
            what = "increase"
        default:
            // The bytes put in are the object's own, which the change moves.
            let from = numbers.next(model.count + 1), count = numbers.next(model.count - from + 1)
            data.replaceBytes(in: R(location, inside), withBytes: data.bytes + from, length: count)
            model.replaceSubrange(location..<(location + inside), with: Array(model[from..<(from + count)]))
            what = "replace with its own bytes"
        }
        same(bytes(data), model, "step \(step), \(what)")
    }
}

// Searching against a walk over every position.
do {
    var numbers = Numbers()
    for _ in 0..<1500 {
        let text = numbers.bytes(numbers.next(40), below: 2)
        let needle = numbers.bytes(numbers.next(5), below: 2)
        let location = numbers.next(text.count + 1), length = numbers.next(text.count - location + 1)
        let data = numbers.next(2) == 0 ? immutable(text) : mutable(text)
        var hits: [Int] = []
        if !needle.isEmpty && length >= needle.count {
            hits = (location...(location + length - needle.count)).filter { Array(text[$0..<($0 + needle.count)]) == needle }
        }
        func expected(_ place: Int?) -> NSRange {
            place.map { R($0, needle.count) } ?? R(NSNotFound, 0)
        }
        func found(_ options: NSData.SearchOptions) -> NSRange {
            data.range(of: Data(needle), options: options, in: R(location, length))
        }
        let context = "\(needle) in \(text) at (\(location), \(length))"
        check(found([]) == expected(hits.first), "\(context): forwards \(found([]))")
        check(found(.backwards) == expected(hits.last), "\(context): backwards \(found(.backwards))")
        check(found(.anchored) == expected(hits.first == location ? location : nil), "\(context): anchored \(found(.anchored))")
        let end = location + length - needle.count
        check(found([.anchored, .backwards]) == expected(hits.last == end ? end : nil), "\(context): anchored backwards")
    }
}

// Who holds the bytes and when they are given back.
do {
    nonisolated(unsafe) var calls = 0
    let buffer = allocated([1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16])
    var value: Data?
    do {
        let data = NSData(bytesNoCopy: buffer, length: 16, deallocator: { pointer, length in
            calls += 1
            check(pointer == buffer && length == 16, "the deallocator gets the buffer and its length")
            free(pointer)
        })
        check(data.bytes == UnsafeRawPointer(buffer), "an immutable object reads the buffer itself")
        value = data as Data
    }
    same(calls, 0, "a value bridged from the object keeps the buffer")
    same(value.map { Array($0) } ?? [], Array(1...16), "and reads it")
    value = nil
    same(calls, 1, "the buffer is given back once, with the last that reads it")

    let kept = allocated([7, 7])
    do { same(bytes(NSData(bytesNoCopy: kept, length: 2, freeWhenDone: false)), [7, 7], "a buffer the caller keeps") }
    do { same(bytes(NSData(bytesNoCopy: kept, length: 2, deallocator: nil)), [7, 7], "without a deallocator the caller keeps it too") }
    same(kept.load(as: UInt8.self), 7, "which is still the caller's")
    free(kept)

    var large = Data((0..<100).map { UInt8($0) })
    let shared = NSData(data: large)
    check(large.withUnsafeBytes { $0.baseAddress! } == shared.bytes, "an object made of a large value shares its storage")
    large[0] = 99
    same(bytes(shared)[0], 0, "a change of the value does not reach the object")
    let slice = NSData(data: large[10..<40])
    same(bytes(slice), (10..<40).map { UInt8($0) }, "the object of a slice holds the slice")
    let own = NSMutableData(data: large)
    own.mutableBytes.storeBytes(of: 55, as: UInt8.self)
    same(large[0], 99, "a mutable object has bytes of its own")

    var borrowed: [UInt8] = Array(repeating: 1, count: 50)
    let copied = borrowed.withUnsafeMutableBytes { buffer in
        NSData(data: Data(bytesNoCopy: buffer.baseAddress!, count: 50, deallocator: .none))
    }
    borrowed[0] = 2
    same(bytes(copied)[0], 1, "the bytes of a value that does not own them are copied")

    let region = mutable([1, 2, 3])
    let regions = region.regions
    region.append([4] as [UInt8], length: 1)
    region.mutableBytes.storeBytes(of: 9, as: UInt8.self)
    same(regions, [Data([1, 2, 3])], "a region does not follow a change of the object")
}

// Sizes: the capacity is a hint, and a length there is no memory for gives nil.
do {
    let hinted = NSMutableData(capacity: Int.max)
    same(hinted?.length, 0, "a capacity that cannot be had makes an empty object")
    hinted?.append([1, 2] as [UInt8], length: 2)
    same(hinted.map { bytes($0) }, [1, 2], "which takes bytes")
    check(NSMutableData(length: Int.max) == nil, "a length there is no memory for")
}

// Base64 with unknown characters skipped, beyond the recorded texts.
do {
    var numbers = Numbers()
    for count in 0..<70 {
        let raw = numbers.bytes(count)
        for options: NSData.Base64EncodingOptions in [.lineLength64Characters, [.lineLength76Characters, .endLineWithLineFeed]] {
            let text = "#" + immutable(raw).base64EncodedString(options: options) + "\u{e9}"
            same(NSData(base64Encoded: text, options: .ignoreUnknownCharacters).map { bytes($0) }, raw, "\(count) bytes come back from the text")
            same(NSData(base64Encoded: Data(text.utf8), options: .ignoreUnknownCharacters).map { bytes($0) }, raw, "and from its bytes")
            check(NSData(base64Encoded: text) == nil, "which do not decode without the option")
        }
        let both = immutable(raw).base64EncodedString(options: [.lineLength64Characters, .lineLength76Characters, .endLineWithLineFeed])
        same(both, immutable(raw).base64EncodedString(), "both lengths give no lines")
    }
    for (text, expected) in [("====", nil), ("Q===", nil), ("QQ=Q", [65, 0, 16]), ("====QUJD", [0, 0, 0, 65, 66, 67]), ("Q Q = =", [65]), ("=", nil)] as [(String, [UInt8]?)] {
        same(NSData(base64Encoded: text, options: .ignoreUnknownCharacters).map { bytes($0) }, expected, "'\(text)' with unknown characters skipped")
    }
}

// Files, in a directory of this run.
do {
    var template = Array("/tmp/nashi-data-objects-XXXXXX".utf8CString)
    guard mkdtemp(&template) != nil else { fatalError("mkdtemp: \(errno)") }
    let directory = String(decoding: template.dropLast().map { UInt8(bitPattern: $0) }, as: UTF8.self)
    let data = immutable([1, 2, 3])
    let path = directory + "/a b%20c", url = URL(fileURLWithPath: path)

    func listing() -> [String] {
        ((try? FileManager.default.contentsOfDirectory(atPath: directory)) ?? ["?"]).sorted()
    }
    /// The domains and codes of the error and of its underlying error, or nothing for none.
    func errors(_ body: () throws -> Void) -> [String] {
        do {
            try body()
            return []
        } catch {
            let error = error as NSError
            let under = error.userInfo[NSUnderlyingErrorKey] as? NSError
            return ["\(error.domain) \(error.code)"] + (under.map { ["\($0.domain) \($0.code)"] } ?? [])
        }
    }
    func cocoa(_ code: Int, _ posix: Int) -> [String] {
        ["NSCocoaErrorDomain \(code)", "NSPOSIXErrorDomain \(posix)"]
    }

    for atomically in [false, true] {
        check(data.write(toFile: path, atomically: atomically), "written by its path")
        same(NSData(contentsOfFile: path).map { bytes($0) }, [1, 2, 3], "read by its path")
        check(immutable([4]).write(to: url, atomically: atomically), "written by its URL")
        same(NSData(contentsOf: url).map { bytes($0) }, [4], "read by its URL, the longer contents gone")
        same(listing(), ["a b%20c"], "one name in the directory")
        check(!data.write(toFile: directory, atomically: atomically), "a directory is not written")
        check(!data.write(toFile: directory + "/none/f", atomically: atomically), "nor a file in a missing directory")
        check(!data.write(to: URL(fileURLWithPath: directory + "/none/f"), atomically: atomically), "nor by a URL")
        same(errors { try data.write(toFile: directory, options: atomically ? .atomic : []) }, cocoa(512, 21), "writing a directory")
        same(errors { try data.write(toFile: directory + "/none/f", options: atomically ? .atomic : []) }, cocoa(4, 2), "writing into a missing directory")
    }
    same(errors { try data.write(toFile: path, options: .withoutOverwriting) }, cocoa(516, 17), "a file that is there is not written over")
    same(NSData(contentsOfFile: path).map { bytes($0) }, [4], "and keeps its bytes")
    same(errors { try data.write(toFile: path + "2", options: .withoutOverwriting) }, [], "one that is not is written")
    for option: NSData.WritingOptions in [.noFileProtection, .completeFileProtection, .completeFileProtectionUnlessOpen,
                                          .completeFileProtectionUntilFirstUserAuthentication, .completeFileProtectionWhenUserInactive] {
        same(errors { try data.write(toFile: path, options: [option, .atomic]) }, [], "written with the protection \(option.rawValue)")
        same(NSData(contentsOfFile: path).map { bytes($0) }, [1, 2, 3], "and read back")
    }

    let six = immutable([0, 255, 128, 1, 2, 3])
    same(errors { try six.write(to: url, options: []) }, [], "written by its URL with options")
    let back = try? NSData(contentsOf: url, options: [])
    same(back.map { bytes($0) }, [0, 255, 128, 1, 2, 3], "and read back by it")
    same(back?.isEqual(to: six as Data), true, "as an equal object")

    let big = immutable((0..<100_000).map { UInt8(truncatingIfNeeded: $0 * 7) })
    check(big.write(toFile: path, atomically: true), "a large file")
    for option: NSData.ReadingOptions in [[], .mappedIfSafe, .alwaysMapped, .uncached, [.mappedIfSafe, .alwaysMapped]] {
        check((try? NSData(contentsOfFile: path, options: option))?.isEqual(big) == true, "read by its path with \(option.rawValue)")
        check((try? NSData(contentsOf: url, options: option))?.isEqual(big) == true, "read by its URL with \(option.rawValue)")
        let changed = try? NSMutableData(contentsOfFile: path, options: option)
        changed?.mutableBytes.storeBytes(of: 77, as: UInt8.self)
        same(changed.map { bytes($0)[0] }, 77, "a mutable object read with \(option.rawValue) is written to")
        same(errors { _ = try NSData(contentsOfFile: directory + "/none", options: option) }, cocoa(260, 2), "reading a missing file")
        same(errors { _ = try NSData(contentsOfFile: directory, options: option) }, cocoa(256, 21), "reading a directory")
        same(errors { _ = try NSData(contentsOfFile: "", options: option) }, ["NSCocoaErrorDomain 258"], "reading the empty path")
    }
    check(NSData(contentsOfFile: "") == nil && NSData(contentsOfFile: directory) == nil && NSData(contentsOf: URL(fileURLWithPath: directory)) == nil,
          "without a throw they give nil")
    check(NSData(contentsOfFile: path + "/") == nil, "a path is taken as it is given")
    check(immutable([]).write(toFile: path, atomically: false), "no bytes are written")
    same(NSData(contentsOfFile: path)?.length, 0, "and read as an empty object")
    check(unlink(path) == 0 && unlink(path + "2") == 0 && rmdir(directory) == 0, "the directory is left empty")
}

// A subclass that overrides the primitives has every other member.
do {
    let data = Counted()
    data.append([1, 2, 3, 4, 5] as [UInt8], length: 5)
    data.replaceBytes(in: R(1, 2), withBytes: [9] as [UInt8], length: 1)
    data.resetBytes(in: R(3, 2))
    same(bytes(data), [1, 9, 4, 0, 0], "the changing members go through the primitives")
    check(data.sets > 0, "among them the setter of the length")
    same(data.subdata(with: R(1, 2)), Data([9, 4]), "subdata")
    check(data.isEqual(to: Data([1, 9, 4, 0, 0])) && data.isEqual(immutable([1, 9, 4, 0, 0])), "equality")
    same(data.hash, immutable([1, 9, 4, 0, 0]).hash, "hash")
    same(data.description, "{length = 5, bytes = 0x0109040000}", "description")
    same(Array(data), [1, 9, 4, 0, 0], "the collection")
    same(Array(data as Data), [1, 9, 4, 0, 0], "the bridge")
    data.setData(Data([3]))
    same(bytes(data.copy() as! NSData), [3], "setData and a copy")
}

// The initializers of a subclass: those that end in init(capacity:) and init(length:), and those
// it inherits, which the mutable class has from NSData.
do {
    let hinted = Tagged(tag: "hinted", capacity: 16)
    same(hinted?.tag, "hinted", "a subclass ends in init(capacity:)")
    same(hinted?.length, 0, "and is empty")
    hinted?.append([1, 2] as [UInt8], length: 2)
    same(hinted.map { bytes($0) }, [1, 2], "and takes bytes")
    let zeros = Tagged(tag: "zeros", length: 3)
    same(zeros?.tag, "zeros", "a subclass ends in init(length:)")
    same(zeros.map { bytes($0) }, [0, 0, 0], "and has that many zeros")
    zeros?.append([4] as [UInt8], length: 1)
    same(zeros.map { bytes($0) }, [0, 0, 0, 4], "and takes bytes")
    check(Tagged(tag: "none", length: Int.max) == nil, "a length there is no memory for gives nil in the subclass too")

    same(Plain().length, 0, "init()")
    same(Plain(capacity: 4)?.length, 0, "init(capacity:)")
    same(Plain(length: 2).map { bytes($0) }, [0, 0], "init(length:)")
    var calls = 0
    let kept = allocated([7, 8])
    for (data, what) in [
        (Plain(bytes: kept, length: 2), "init(bytes:length:)"),
        (Plain(bytesNoCopy: allocated([7, 8]), length: 2), "init(bytesNoCopy:length:)"),
        (Plain(bytesNoCopy: kept, length: 2, freeWhenDone: false), "init(bytesNoCopy:length:freeWhenDone:)"),
        (Plain(bytesNoCopy: kept, length: 2, deallocator: { _, _ in calls += 1 }), "init(bytesNoCopy:length:deallocator:)"),
        (Plain(data: Data([7, 8])), "init(data:)"),
        (Plain(base64Encoded: "Bwg="), "init(base64Encoded:options:) of a text"),
        (Plain(base64Encoded: Data("Bwg=".utf8)), "init(base64Encoded:options:) of bytes"),
    ] as [(Plain?, String)] {
        data?.append([9] as [UInt8], length: 1)
        same(data.map { bytes($0) }, [7, 8, 9], what)
        same(data?.tag, "plain", what)
    }
    same(calls, 1, "the deallocator of a mutable object is called once")
    free(kept)

    var template = Array("/tmp/nashi-data-objects-XXXXXX".utf8CString)
    let descriptor = mkstemp(&template)
    guard descriptor >= 0, write(descriptor, [7, 8] as [UInt8], 2) == 2, close(descriptor) == 0 else { fatalError("mkstemp: \(errno)") }
    let path = String(decoding: template.dropLast().map { UInt8(bitPattern: $0) }, as: UTF8.self), url = URL(fileURLWithPath: path)
    for (data, what) in [
        (Plain(contentsOfFile: path), "init(contentsOfFile:)"), (try? Plain(contentsOfFile: path, options: []), "init(contentsOfFile:options:)"),
        (Plain(contentsOf: url), "init(contentsOf:)"), (try? Plain(contentsOf: url, options: []), "init(contentsOf:options:)"),
        (mapped(Plain.self, path), "init(contentsOfMappedFile:)"),
    ] as [(Plain?, String)] {
        data?.append([9] as [UInt8], length: 1)
        same(data.map { bytes($0) }, [7, 8, 9], what)
    }
    check(unlink(path) == 0, "the file is removed")
}

// The selectors of the Objective-C names.
do {
    for selector in ["initWithBytes:length:", "initWithBytesNoCopy:length:", "initWithBytesNoCopy:length:freeWhenDone:", "initWithData:", "initWithContentsOfFile:",
                     "initWithContentsOfFile:options:error:", "initWithContentsOfMappedFile:", "initWithBase64EncodedString:options:", "initWithBase64EncodedData:options:",
                     "initWithCoder:", "encodeWithCoder:", "length", "bytes", "getBytes:", "getBytes:length:", "getBytes:range:", "subdataWithRange:", "rangeOfData:options:range:",
                     "isEqualToData:", "writeToFile:atomically:", "writeToFile:options:error:", "base64EncodedStringWithOptions:", "base64EncodedDataWithOptions:",
                     "copyWithZone:", "mutableCopyWithZone:", "description", "debugDescription"] {
        check(class_respondsToSelector(NSData.self, Selector(selector)), "-[NSData \(selector)]")
    }
    for selector in ["initWithCapacity:", "initWithLength:", "setLength:", "mutableBytes", "appendBytes:length:", "appendData:", "increaseLengthBy:", "replaceBytesInRange:withBytes:",
                     "replaceBytesInRange:withBytes:length:", "resetBytesInRange:", "setData:"] {
        check(class_respondsToSelector(NSMutableData.self, Selector(selector)), "-[NSMutableData \(selector)]")
        check(!class_respondsToSelector(NSData.self, Selector(selector)), "-[NSData \(selector)] is not there")
    }
    for selector in ["dataWithContentsOfMappedFile:", "supportsSecureCoding"] {
        check(class_respondsToSelector(object_getClass(NSData.self), Selector(selector)), "+[NSData \(selector)]")
    }
}

print("checks: \(checks)")
