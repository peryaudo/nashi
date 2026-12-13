// SPDX-License-Identifier: Apache-2.0
// The program IndexSets: what the probes of Foundation/NSIndexSet and Foundation/IndexSet do not
// observe of the index-set classes and the bridge on the Nashi target
// (docs/spec/Foundation/NSIndexSet.md, "Not probed" and "On the target"): the members at inputs
// the oracle did not record, checked against a plain model (a Swift Set of the indexes), the
// selectors of the Objective-C names, and the choices recorded as unobserved. Without an
// argument it prints one line for every check that fails and, last, the number of checks made,
// which the test states. With an argument it reaches the call the argument names and must not
// come back.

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

// NSCoding R9 and the choices under "Not probed" in NSIndexSet.md.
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

    let writer = NSKeyedArchiver(requiringSecureCoding: true)
    source.encode(with: writer)
    let reader = try NSKeyedUnarchiver(forReadingFrom: writer.encodedData)
    check(NSIndexSet(coder: reader)?.count == 0 && reader.error == nil, "empty keyed set")
}

final class RangeCoder: NSCoder {
    var buffer: UnsafeMutableRawPointer?
    var count = 0
    var failure: (any Error)?
    override var error: (any Error)? { failure }
    deinit { buffer?.deallocate() }

    override func encodeBytes(_ bytes: UnsafeRawPointer?, length: Int) {
        buffer?.deallocate()
        buffer = .allocate(byteCount: length, alignment: 1)
        buffer!.copyMemory(from: bytes!, byteCount: length)
        count = length
    }

    override func decodeBytes(withReturnedLength length: UnsafeMutablePointer<Int>) -> UnsafeMutableRawPointer? {
        length.pointee = count
        return buffer
    }
}

do {
    let coder = RangeCoder()
    check(NSIndexSet(coder: coder) == nil, "missing bytes")
    let wide = NSIndexSet(indexesIn: R(0, Int.max))
    wide.encode(with: coder)
    check(NSIndexSet(coder: coder)?.isEqual(wide) == true, "unkeyed wide set")
    check(NSMutableIndexSet(coder: coder)?.isEqual(wide) == true, "inherited unkeyed initializer")
    coder.failure = NSError(domain: "RangeCoder", code: 1)
    check(NSIndexSet(coder: coder) == nil, "an error invalidates even a complete record")
    coder.failure = nil
    coder.count -= 1
    check(NSIndexSet(coder: coder) == nil, "truncated pair")
    for length in [Int.min, -1, 0, MemoryLayout<Int>.size - 1] {
        coder.count = length
        check(NSIndexSet(coder: coder) == nil, "invalid record length: \(length)")
    }
    let invalid = [[-1], [1], [1, 3, 3], [1, 3, 2], [2, 0, 4, 3, 6],
                   [2, 0, 4, 4, 6], [2, 4, 6, 0, 2],
                   [1, Int.min, 0], [2, Int.min, -1, 0, 1]]
    for words in invalid {
        words.map { $0.littleEndian }.withUnsafeBytes { coder.encodeBytes($0.baseAddress, length: $0.count) }
        check(NSIndexSet(coder: coder) == nil, "invalid range count, bounds or total: \(words)")
    }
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
