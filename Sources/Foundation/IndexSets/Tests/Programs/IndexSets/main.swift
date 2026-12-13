// SPDX-License-Identifier: Apache-2.0
// The program IndexSets: what the probes of Foundation/NSIndexSet and Foundation/IndexSet do not
// observe of the index-set classes and the bridge on the Nashi target
// (docs/spec/Foundation/NSIndexSet.md, "Not probed" and "On the target"): the members at inputs
// the oracle did not record, checked against a plain model (a Swift Set of the indexes), the
// selectors of the Objective-C names, and the choices recorded as unobserved. Without an
// argument it prints one line for every check that fails and, last, the number of checks made,
// which the test states. With "rearchive" it exchanges archives with the host. Each other
// argument reaches the call it names and must not come back.

import Foundation

nonisolated(unsafe) var checks = 0

func check(_ holds: Bool, _ what: @autoclosure () -> String, line: Int = #line) {
    checks += 1
    if !holds {
        print("main.swift:\(line): \(what())")
    }
}

func R(_ location: Int, _ length: Int) -> NSRange {
    NSRange(location: location, length: length)
}

func indexes(_ set: NSIndexSet) -> [Int] {
    var found: [Int] = []
    set.enumerate { value, _ in found.append(value) }
    return found
}

func ranges(_ set: NSIndexSet) -> [[Int]] {
    var found: [[Int]] = []
    set.enumerateRanges { range, _ in found.append([range.location, range.length]) }
    return found
}

/// A sequence of numbers that is the same in every run.
struct Numbers {
    var state: UInt64 = 0x9E37_79B9_7F4A_7C15
    mutating func next(_ bound: Int) -> Int {
        state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
        return Int((state >> 33) % UInt64(bound))
    }
}

if CommandLine.arguments.count > 1 {
    let set = NSMutableIndexSet()
    switch CommandLine.arguments[1] {
    case "rearchive":
        guard CommandLine.arguments.count == 3,
              let archive = Data(base64Encoded: CommandLine.arguments[2]),
              let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSIndexSet.self, from: archive)
        else { exit(1) }
        print(ranges(decoded))
        let encoded = try NSKeyedArchiver.archivedData(withRootObject: decoded, requiringSecureCoding: true)
        print(encoded.base64EncodedString())
        exit(0)
    case "init-index-notfound": _ = NSIndexSet(index: NSNotFound)
    case "init-range-past-notfound": _ = NSIndexSet(indexesIn: R(NSNotFound - 1, 2))
    case "init-range-overflow": _ = NSIndexSet(indexesIn: R(NSNotFound - 1, Int.max))
    case "add-notfound": set.add(NSNotFound)
    case "add-in-past-notfound": set.add(in: R(NSNotFound - 1, 2))
    case "mutable-init-index-notfound": _ = NSMutableIndexSet(index: NSNotFound)
    case "shift-to-notfound":
        set.add(NSNotFound - 2)
        set.shiftIndexesStarting(at: 0, by: 2)
    case "shift-past-notfound":
        set.add(5)
        set.shiftIndexesStarting(at: 3, by: Int.max)
    case "decode-past-notfound": try checkCorrupt(1, location: Int.max, length: 1)
    case "decode-packed-past-notfound":
        try checkCorrupt(2, bytes: [0, 1] + [UInt8](repeating: 255, count: 8) + [127, 1])
    case "decode-negative-end": try checkCorrupt(1, length: -1)
    case "decode-minimum-length": try checkCorrupt(1, length: Int.min)
    case "init-coder": _ = NSIndexSet(coder: NSCoder())
    case "mutable-init-coder": _ = NSMutableIndexSet(coder: NSCoder())
    case "encode-with": set.encode(with: NSCoder())
    case "indexset-insert-ending-below-zero":
        var value = IndexSet()
        value.insert(integersIn: -3 ..< -1)
    case "indexset-insert-length-overflow":
        var value = IndexSet()
        value.insert(integersIn: Int.min ..< 1)
    case "indexset-decode-ending-below-zero":
        _ = try? JSONDecoder().decode(IndexSet.self, from: Data(#"{"indexes":[{"location":-5,"length":2}]}"#.utf8))
    default: break
    }
    print("returned")
    exit(1)
}

// The members against a model: random sets of indexes below 64, changed at random.
do {
    var numbers = Numbers()
    for _ in 0..<300 {
        let set = NSMutableIndexSet()
        var model = Set<Int>()
        for _ in 0..<numbers.next(12) {
            let location = numbers.next(64)
            let length = numbers.next(6)
            switch numbers.next(4) {
            case 0:
                set.add(location)
                model.insert(location)
            case 1:
                set.add(in: R(location, length))
                model.formUnion(location..<(location + length))
            case 2:
                set.remove(location)
                model.remove(location)
            default:
                set.remove(in: R(location, length))
                model.subtract(location..<(location + length))
            }
        }
        let sorted = model.sorted()
        check(indexes(set) == sorted, "the indexes of \(sorted): \(indexes(set))")
        check(set.count == sorted.count, "the count of \(sorted)")
        check(set.firstIndex == (sorted.first ?? NSNotFound) && set.lastIndex == (sorted.last ?? NSNotFound), "the ends of \(sorted)")
        let probe = numbers.next(70) - 3
        check(set.contains(probe) == model.contains(probe), "contains \(probe) in \(sorted)")
        check(set.indexGreaterThanIndex(probe) == (sorted.first { $0 > probe } ?? NSNotFound), "above \(probe) in \(sorted)")
        check(set.indexGreaterThanOrEqual(to: probe) == (sorted.first { $0 >= probe } ?? NSNotFound), "at or above \(probe) in \(sorted)")
        check(set.indexLessThanIndex(probe) == (sorted.last { $0 < probe } ?? NSNotFound), "below \(probe) in \(sorted)")
        check(set.indexLessThanOrEqual(to: probe) == (sorted.last { $0 <= probe } ?? NSNotFound), "at or below \(probe) in \(sorted)")
        let window = R(numbers.next(64), numbers.next(20))
        let inWindow = sorted.filter { $0 >= window.location && $0 < window.location + window.length }
        check(set.countOfIndexes(in: window) == inWindow.count, "the count in \(window) of \(sorted)")
        check(set.intersects(in: window) == !inWindow.isEmpty, "intersects \(window) of \(sorted)")
        check(set.contains(in: window) == (window.length > 0 && inWindow.count == window.length), "contains \(window) of \(sorted)")
        var seen: [Int] = []
        set.enumerate(in: window, options: .reverse) { value, _ in seen.append(value) }
        check(seen == inWindow.reversed(), "the reverse walk of \(window) in \(sorted)")
        check(Array(set.indexes(in: window, options: [], passingTest: { value, _ in value % 2 == 0 })) == inWindow.filter { $0 % 2 == 0 }, "the even indexes in \(window) of \(sorted)")
        let bridged = set as IndexSet
        check(Array(bridged) == sorted && bridged.rangeView.map { [$0.lowerBound, $0.count] } == ranges(set), "the bridge of \(sorted)")
        check((bridged as NSIndexSet).isEqual(set) && (bridged as NSIndexSet).hash == set.hash, "equal and one hash for \(sorted)")
        let start = numbers.next(64)
        let delta = numbers.next(20) - 10
        set.shiftIndexesStarting(at: start, by: delta)
        var shifted = Set<Int>()
        for value in sorted where value < start && !(delta < 0 && value >= start + delta) {
            shifted.insert(value)
        }
        for value in sorted where value >= start && value + delta >= 0 {
            shifted.insert(value + delta)
        }
        check(indexes(set) == shifted.sorted(), "\(sorted) shifted at \(start) by \(delta): \(indexes(set))")
    }
}

// The choices "Not probed" names.
do {
    let set = NSMutableIndexSet(indexSet: [2, 3])
    check(set.indexGreaterThanIndex(Int.max) == 2, "the argument plus one wraps to the smallest integer")
    check(NSIndexSet(indexesIn: R(5, -1)).count == 0 && set.countOfIndexes(in: R(0, -4)) == 0, "a negative length is no index")
    set.add(in: R(9, -2))
    check(indexes(set) == [2, 3], "a range of negative length adds nothing")
    check(set.countOfIndexes(in: R(1, Int.max)) == 2 && set.contains(in: R(3, Int.max)) == false && set.intersects(in: R(3, Int.max)), "a range whose end does not fit reaches the largest integer")
    set.remove(in: R(3, Int.max))
    check(indexes(set) == [2], "removing a range whose end does not fit")
    let shifted = NSMutableIndexSet(indexSet: [1, 4, 5])
    shifted.shiftIndexesStarting(at: 4, by: -6)
    check(indexes(shifted) == [], "an index moved below 0 is dropped, as is the stretch below the start")
    let partly = NSMutableIndexSet(indexSet: [1, 6, 9])
    partly.shiftIndexesStarting(at: 6, by: -7)
    check(indexes(partly) == [2], "of two moved indexes, the one below 0 is dropped")
    let negative = NSMutableIndexSet(indexSet: [1, 2])
    negative.shiftIndexesStarting(at: -3, by: -1)
    check(indexes(negative) == [1, 2], "a negative start moves nothing left either")
    var buffer = [Int](repeating: -7, count: 3)
    var range = R(0, 10)
    check(buffer.withUnsafeMutableBufferPointer { NSIndexSet(indexSet: [1, 2]).getIndexes($0.baseAddress!, maxCount: -1, inIndexRange: &range) } == 0, "a negative count copies nothing")
    check(buffer == [-7, -7, -7] && range.location == 0 && range.length == 10, "and leaves the buffer and the range")
    var emptied = IndexSet([4])
    emptied.remove(4)
    check((emptied as NSIndexSet) === (IndexSet() as NSIndexSet), "every empty IndexSet bridges to one object")
    var wide = IndexSet([10])
    wide.insert(integersIn: -1..<100)
    check(Array(wide) == [10] + Array(-1..<100), "a range from -1 that ends past 64 is held as given, after the member")
    var single = IndexSet()
    single.insert(-1)
    var joined = IndexSet([5])
    joined.formUnion(single)
    check(Array(single) == [-1] && Array(joined) == [5, -1], "insert(_:) and formUnion hold -1 as given, after 5")
    func inserting(_ value: Int, into members: IndexSet) -> IndexSet {
        var set = members
        set.insert(value)
        return set
    }
    func bothWays(_ a: IndexSet, _ b: IndexSet) -> [Bool] { [a == b, b == a] }
    check(bothWays(inserting(-1, into: [9, 30]), [9, 30, 63]) == [true, true], "-1 equals 63 against a set within 0..<64")
    check(bothWays(inserting(-5, into: [9, 30]), [9, 30, 59]) == [true, true], "-5 equals 59 against a set within 0..<64")
    check(bothWays(inserting(-1, into: [9, 63]), [9, 63]) == [false, false], "sets of unequal counts differ")
    check(bothWays(inserting(-1, into: [9, 100]), [9, 63]) == [false, false] && bothWays([100], [36]) == [false, false], "a member past 63 is not taken modulo 64")
    check(bothWays([0, 1], [0, 2]) == [false, false] && bothWays(IndexSet(0..<64), IndexSet(1..<65)) == [false, false], "sets of other members differ")
    let before = inserting(-1, into: [9])
    let after = IndexSet([9]).union(IndexSet(integer: -1))
    check(bothWays(before, after) == [false, false] && before.hashValue == after.hashValue, "the same two ranges in another order: unequal, one hash")
    var huge = IndexSet([5])
    huge.insert(integersIn: -1..<(Int.max - 1))
    check(huge.hashValue == huge.hashValue && bothWays(huge, [5]) == [false, false], "a count past Int.max ends neither the hash nor ==")
    let top = NSMutableIndexSet()
    top.add(in: R(NSNotFound - 1, 1))
    top.remove(NSNotFound)
    check(top.count == 1 && top.lastIndex == NSNotFound - 1, "the top index is kept, and NSNotFound is never there to remove")
}

// NSCoding R9 and the archive fields of NSIndexSet.md [CL].
do {
    check(NSIndexSet.supportsSecureCoding && NSMutableIndexSet.supportsSecureCoding, "both support secure coding")
    let value = IndexSet([1, 2, 5])
    let data = try NSKeyedArchiver.archivedData(withRootObject: value, requiringSecureCoding: true)
    let result = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSIndexSet.self], from: data) as? NSIndexSet
    check(result.map(indexes) == [1, 2, 5], "secure round trip of a bridged IndexSet")

    let source = NSMutableIndexSet(indexesIn: R(-3, 5))
    source.add(NSNotFound - 1)
    let snapshot = try NSKeyedArchiver.archivedData(withRootObject: source, requiringSecureCoding: true)
    source.removeAllIndexes()
    let restored = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSMutableIndexSet.self, from: snapshot)
    check(restored.map(ranges) == [[-3, 5], [NSNotFound - 1, 1]], "archive retains original ranges")
    restored?.add(2)
    check(restored.map(ranges) == [[-3, 6], [NSNotFound - 1, 1]], "mutable after decoding")

    // R10. Adding a range to an empty set can change the run before encoding.
    let added = NSMutableIndexSet()
    added.add(in: R(-4, 6))
    added.add(NSNotFound - 1)
    let stored = [[60, 4], [NSNotFound - 1, 1]]
    check(ranges(added) == stored && added.count == 5, "negative insertion uses the low word")
    let archive = try NSKeyedArchiver.archivedData(withRootObject: added, requiringSecureCoding: true)
    let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSMutableIndexSet.self, from: archive)
    check(decoded.map(ranges) == stored && decoded?.count == 5, "archive holds the inserted runs")
    decoded?.add(59)
    check(decoded.map(ranges) == [[59, 5], [NSNotFound - 1, 1]] && decoded?.count == 6 &&
          ranges(added) == stored, "decoded runs can grow independently")

    let writer = NSKeyedArchiver(requiringSecureCoding: true)
    source.encode(with: writer)
    let reader = try NSKeyedUnarchiver(forReadingFrom: writer.encodedData)
    check(NSIndexSet(coder: reader)?.count == 0 && reader.error == nil, "empty keyed set")
}

// R1–R4, R7–R9. Record the typed read, presence check and failure callback.
final class RangeCoder: NSCoder {
    var integers: [String: Int] = [:]
    var objects: [String: NSData] = [:]
    var failure: (any Error)?
    var requested: [String] = []
    var calls: [String] = []
    var failures: [NSError] = []
    override var allowsKeyedCoding: Bool { true }
    override func containsValue(forKey key: String) -> Bool {
        calls.append("contains " + key)
        return objects[key] != nil || integers[key] != nil
    }
    override func failWithError(_ error: any Error) {
        failures.append(error as NSError)
        super.failWithError(error)
    }
    override var decodingFailurePolicy: DecodingFailurePolicy { .setErrorAndReturn }
    override var error: (any Error)? { super.error ?? failure }
    override func encode(_ value: Int, forKey key: String) { integers[key] = value }
    override func encode(_ object: Any?, forKey key: String) { objects[key] = object as? NSData }
    override func decodeInteger(forKey key: String) -> Int {
        calls.append("integer " + key)
        return integers[key]!
    }
    override func decodeObject(of classes: [AnyClass]?, forKey key: String) -> Any? {
        calls.append("object " + key)
        requested = (classes ?? []).map { String(cString: class_getName($0)) }
        return objects[key]
    }
}

do {
    let empty = RangeCoder()
    NSIndexSet().encode(with: empty)
    check(empty.integers == ["NSRangeCount": 0] && empty.objects.isEmpty, "empty archive has only a count")
    empty.objects["NSRangeData"] = NSData()
    check(NSIndexSet(coder: empty)?.count == 0 && empty.calls == ["integer NSRangeCount"], "accept empty data from [CL]")
    empty.objects = [:]
    check(NSIndexSet(coder: empty)?.count == 0 && empty.requested.isEmpty, "zero needs no data")
    empty.integers["NSRangeCount"] = -1
    check(NSIndexSet(coder: empty)?.count == 0 && empty.requested.isEmpty, "negative range count")

    let single = RangeCoder()
    let wide = NSIndexSet(indexesIn: R(0, Int.max))
    wide.encode(with: single)
    check(single.integers == ["NSRangeCount": 1, "NSLocation": 0, "NSLength": Int.max] &&
          single.objects.isEmpty, "one range uses integer fields alone")
    check(NSIndexSet(coder: single)?.isEqual(wide) == true, "wide set")
    check(NSMutableIndexSet(coder: single)?.isEqual(wide) == true, "inherited initializer")
    single.integers["NSLength"] = 0
    check(NSIndexSet(coder: single)?.count == 0, "zero length")

    let coder = RangeCoder()
    let set = NSMutableIndexSet(indexesIn: R(2, 7))
    set.add(in: R(128, 129))
    set.add(16384)
    set.encode(with: coder)
    let packed = Data([2, 7, 128, 1, 129, 1, 128, 128, 1, 1])
    check(coder.integers == ["NSRangeCount": 3] && coder.objects.count == 1 &&
          coder.objects["NSRangeData"] is NSMutableData && coder.objects["NSRangeData"] as Data? == packed, "packed locations and lengths")
    check(NSIndexSet(coder: coder)?.isEqual(set) == true && coder.requested == ["NSData"], "typed range data")
    check(coder.calls == ["integer NSRangeCount", "contains NSRangeData", "object NSRangeData"], "key order")
    let failure = NSError(domain: "RangeCoder", code: 1)
    coder.failure = failure
    check(NSIndexSet(coder: coder)?.isEqual(set) == true && coder.error as NSError? === failure,
          "a complete record does not clear an existing error")
    check(coder.failures.isEmpty, "complete records leave an earlier error intact")
    coder.objects["NSRangeData"] = packed.dropLast() as NSData
    let truncated = NSIndexSet(coder: coder)
    let reported = coder.error as NSError?
    check(truncated == nil && reported?.domain == NSCocoaErrorDomain && reported?.code == NSCoderReadCorruptError,
          "a truncated record reports corruption even after a previous error")

    check(coder.failures.count == 1 && coder.failures.first === reported, "one failure for truncated range data")

    let maximum = [UInt8](repeating: 255, count: 8) + [127]
    let minusOne = [UInt8](repeating: 255, count: 9) + [1]
    let accepted: [([UInt8], [[Int]])] = [
        ([5] + minusOne + [40, 3], [[5, 59]]),
        ([0] + maximum + [0, 1], [[0, Int.max]]),
        ([0] + maximum + [1, 2], [[0, Int.max]]),
        ([0, 4, 4, 2], [[0, 6]]), ([0, 4, 3, 3], [[0, 6]]), ([4, 2, 0, 2], [[0, 2], [4, 2]]),
        ([0, 4, 7, 0], [[0, 4]]), ([128, 0, 1, 4, 1], [[0, 1], [4, 1]])
    ]
    for (bytes, expected) in accepted {
        let reader = RangeCoder()
        reader.integers["NSRangeCount"] = 2
        reader.objects["NSRangeData"] = Data(bytes) as NSData
        let result = NSIndexSet(coder: reader)
        check(result.map(ranges) == expected && result?.count == expected.reduce(0, { $0 + $1[1] }) &&
              reader.error == nil && reader.failures.isEmpty, "decoded ranges: \(bytes)")
    }
}

func archiveReader(_ count: Int, bytes: [UInt8]? = nil, location: Int = 0, length: Int = 0) throws -> NSKeyedUnarchiver {
    let writer = NSKeyedArchiver(requiringSecureCoding: true)
    writer.encode(count, forKey: "NSRangeCount")
    writer.encode(location, forKey: "NSLocation")
    writer.encode(length, forKey: "NSLength")
    if let bytes { writer.encode(NSData(data: Data(bytes)), forKey: "NSRangeData") }
    return try NSKeyedUnarchiver(forReadingFrom: writer.encodedData)
}

func checkCorrupt(_ count: Int, bytes: [UInt8]? = nil, location: Int = 0, length: Int = 0,
                  line: Int = #line) throws {
    let reader = try archiveReader(count, bytes: bytes, location: location, length: length)
    let result = NSIndexSet(coder: reader)
    let error = reader.error as NSError?
    check(result == nil && error?.domain == NSCocoaErrorDomain && error?.code == NSCoderReadCorruptError,
          "corrupt record at line \(line): \(count), \(bytes as Any), \(location), \(length)")
}

try checkCorrupt(2)
try checkCorrupt(Int.max, bytes: [0, 1, 3, 1])
try checkCorrupt(1, location: Int.min, length: -1)
let maximum = [UInt8](repeating: 255, count: 8) + [127]
// R8. A length sum above Int.max is valid when the union still fits.
let overlap = try archiveReader(2, bytes: [0] + maximum + [0, 1])
let union = NSIndexSet(coder: overlap)
check(union?.count == Int.max && union.map(ranges) == [[0, Int.max]] && overlap.error == nil,
      "secure decoder counts overlapping indexes once")

let invalid: [[UInt8]] = [
    [], [0], [0, 1], [0, 1, 4], [0, 1, 4, 128], [0, 1, 4, 1, 7], [0, 1, 4, 1, 7, 1],
    [0, 1] + maximum + [128],
    [0, 1, 4] + [UInt8](repeating: 128, count: 9) + [1],
    [0, 1] + [UInt8](repeating: 128, count: 9) + [2, 1],
    [0, 1] + [UInt8](repeating: 128, count: 10) + [0, 1]
]
for bytes in invalid { try checkCorrupt(2, bytes: bytes) }

// R5. An error can accompany any field, even a supplied zero.
final class WordCoder: NSCoder {
    var words: [UInt32] = []
    var offset = 0
    var errorAt: Int?
    let marker = NSError(domain: "WordCoder", code: 1)
    override var error: (any Error)? { errorAt.map { offset >= $0 } == true ? marker : nil }
    override func encodeValue(ofObjCType type: UnsafePointer<CChar>, at address: UnsafeRawPointer) {
        precondition(String(cString: type) == "I")
        words.append(address.load(as: UInt32.self))
    }
    override func decodeValue(ofObjCType type: UnsafePointer<CChar>, at address: UnsafeMutableRawPointer, size: Int) {
        precondition(String(cString: type) == "I" && size == MemoryLayout<UInt32>.size)
        address.storeBytes(of: words[offset], as: UInt32.self)
        offset += 1
    }
}

do {
    let coder = WordCoder()
    let source = NSMutableIndexSet(indexesIn: R(8, 2))
    source.add(Int(UInt32.max))
    source.encode(with: coder)
    check(coder.words == [2, 8, 2, UInt32.max, 1], "one unsigned int per field")
    check(NSMutableIndexSet(coder: coder)?.isEqual(source) == true && coder.offset == 5, "unsigned round trip")
    let wide = WordCoder()
    NSIndexSet(indexesIn: R(Int(UInt32.max) + 1, Int(UInt32.max) + 3)).encode(with: wide)
    check(wide.words == [1, 0, 2], "both wide fields truncate")
    for position in 0...3 {
        for length: UInt32 in [0, 3] {
            let reader = WordCoder()
            reader.words = [1, 0, length]
            reader.errorAt = position
            let decoded = NSIndexSet(coder: reader)
            let expected = length == 0 ? [] : [[0, Int(length)]]
            check(decoded.map(ranges) == expected && decoded?.count == Int(length) &&
                  reader.offset == 3 && reader.error as NSError? === reader.marker, "error at field \(position)")
        }
    }

    // A newly reported error must not stop the next pair of reads.
    for position in 1...5 {
        let reader = WordCoder()
        reader.words = [2, 4, 3, 0, 2]
        reader.errorAt = position
        let decoded = NSMutableIndexSet(coder: reader)
        check(decoded.map(ranges) == [[0, 2], [4, 3]] && decoded?.count == 5 &&
              reader.offset == 5 && reader.error as NSError? === reader.marker, "two runs with error at field \(position)")
    }

    // R8. Ends 0 and 64 both produce the same run. End 65 keeps the signed length.
    let negativeLengths = [(12, -4, 12, 52), (1, -1, 1, 63), (65, -1, 1, 63),
                           (66, -1, 66, -1), (67, -2, 67, -2)]
    for (location, length, start, count) in negativeLengths {
        for kind: NSIndexSet.Type in [NSIndexSet.self, NSMutableIndexSet.self] {
            let reader = RangeCoder()
            reader.integers = ["NSRangeCount": 1, "NSLocation": location, "NSLength": length]
            let decoded = kind.init(coder: reader)
            let expected = [[start, count]]
            check(decoded.map(ranges) == expected && decoded?.count == count &&
                  (decoded is NSMutableIndexSet) == (kind == NSMutableIndexSet.self) &&
                  reader.calls == ["integer NSRangeCount", "integer NSLocation", "integer NSLength"] &&
                  reader.error == nil && reader.failures.isEmpty, "decode \(kind) range (\(location), \(length))")
            let copy = decoded?.copy() as? NSIndexSet
            let output = RangeCoder()
            copy?.encode(with: output)
            check(copy.map(ranges) == expected && copy?.count == count && output.objects.isEmpty &&
                  output.integers == ["NSRangeCount": 1, "NSLocation": start, "NSLength": count],
                  "copy and re-encode \(kind) range (\(location), \(length))")
        }
    }
    // R10. The highest index in the receiver determines whether insertion fits in one word.
    let low = NSMutableIndexSet(index: 63)
    low.add(in: R(-6, 9))
    check(low.count == 6 && ranges(low) == [[58, 6]], "merge in the low word")
    let high = NSMutableIndexSet(index: 64)
    high.add(in: R(-6, 9))
    check(high.count == 10 && ranges(high).isEmpty, "wrapped start outside the low word")
    high.removeAllIndexes()
    check(high.count == 0 && ranges(high).isEmpty, "clear all stored runs")
}

// The selectors of the Objective-C names.
do {
    let immutable: [String] = ["initWithIndex:", "initWithIndexesInRange:", "initWithIndexSet:", "containsIndex:", "containsIndexes:",
                               "containsIndexesInRange:", "intersectsIndexesInRange:", "count", "countOfIndexesInRange:", "isEqualToIndexSet:",
                               "firstIndex", "lastIndex", "indexLessThanIndex:", "indexLessThanOrEqualToIndex:", "indexGreaterThanOrEqualToIndex:",
                               "indexGreaterThanIndex:", "getIndexes:maxCount:inIndexRange:", "copyWithZone:", "mutableCopyWithZone:", "description"]
    for name in immutable {
        check(NSIndexSet.instancesRespond(to: Selector(name)), "NSIndexSet answers \(name)")
    }
    for name in ["addIndex:", "addIndexes:", "addIndexesInRange:", "removeIndex:", "removeIndexes:", "removeAllIndexes",
                 "removeIndexesInRange:", "shiftIndexesStartingAtIndex:by:"] {
        check(NSMutableIndexSet.instancesRespond(to: Selector(name)) && !NSIndexSet.instancesRespond(to: Selector(name)), "only NSMutableIndexSet answers \(name)")
    }
    check(String(cString: class_getName(NSIndexSet.self)) == "NSIndexSet" && String(cString: class_getName(NSMutableIndexSet.self)) == "NSMutableIndexSet", "the runtime names of the classes")
}

// The declarations the conformances need.
do {
    func reference<T: ReferenceConvertible>(_: T.Type) -> Any.Type { T.ReferenceType.self }
    check(reference(IndexSet.self) == NSIndexSet.self, "IndexSet.ReferenceType is NSIndexSet")
    let copying: (any NSCopying, any NSMutableCopying, any NSSecureCoding) = (NSIndexSet(), NSIndexSet(), NSMutableIndexSet())
    check(copying.0 is NSIndexSet && copying.2 is NSMutableIndexSet, "the protocols of the classes")
}

print("checks: \(checks)")
