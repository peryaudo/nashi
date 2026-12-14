// SPDX-License-Identifier: Apache-2.0
// The classes NSIndexSet and NSMutableIndexSet, from
// https://developer.apple.com/documentation/foundation/nsindexset,
// https://developer.apple.com/documentation/foundation/nsmutableindexset, the pages of their
// members and the oracle's answers (docs/spec/Foundation/NSIndexSet.md; each item named below
// is one of that memo). The selectors are those of the Objective-C side of the
// same pages; the members that take a block have none, as in NSDictionary. `description` is
// added in IndexSetSupport.m, since Swift cannot override the root class's. The class as a Sequence,
// with NSIndexSetIterator, is in ThirdParty/swift-overlay/Sources/Foundation/IndexSetMembers.swift.
//
// A set is held as its maximal ranges, ascending. Indexes are compared as signed integers: a
// negative index is stored as given (C2, C3, M1) and the neighbours wrap at the ends (N2). The
// options never run a block concurrently, which the pages permit; `.reverse` walks downward.

import ObjectiveC
import FoundationEssentials

// https://developer.apple.com/documentation/foundation/nsrangepointer
public typealias NSRangePointer = UnsafeMutablePointer<NSRange>

@objc(NSIndexSet)
open class NSIndexSet: NSObject, NSCopying, NSMutableCopying, NSSecureCoding {
    internal var ranges: [Range<Int>]
    // R8, R10. Outside the bit mask, unsigned runs whose end wraps below
    // their start can contribute to count without forming an iterable Range.
    fileprivate var wrapped: [NSRange] = []

    private var records: [NSRange] {
        let ordinary = ranges.map { NSRange(location: $0.lowerBound, length: $0.upperBound &- $0.lowerBound) }
        if wrapped.isEmpty { return ordinary }
        return (ordinary + wrapped).sorted { $0.location < $1.location }
    }

    internal init(normalizedRanges: [Range<Int>]) {
        ranges = normalizedRanges
        super.init()
    }

    public override init() {
        ranges = []
        super.init()
    }

    @objc(initWithIndexesInRange:)
    public init(indexesIn range: NSRange) {
        let span = NSIndexSet.span(of: range, member: "NSIndexSet.init(indexesIn:)")
        ranges = span.isEmpty ? [] : [span]
        super.init()
    }

    @objc(initWithIndexSet:)
    public init(indexSet: IndexSet) {
        ranges = indexSet.ranges
        super.init()
    }

    // docs/spec/Foundation/NSCoding.md D2 (NSSecureCoding).
    open class var supportsSecureCoding: Bool { true }

    // R5, R7–R9. A decoder can supply a field and report an error together.
    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        ranges = []
        super.init()
        if !coder.allowsKeyedCoding {
            func read() -> Int {
                var field: UInt32 = 0
                coder.decodeValue(ofObjCType: "I", at: &field, size: MemoryLayout<UInt32>.size)
                return Int(field)
            }
            for _ in 0..<read() {
                let location = read()
                let length = read()
                if length > 0 { ranges.append(location..<(location + length)) }
            }
        } else {
            let count = coder.decodeInteger(forKey: "NSRangeCount")
            if count == 1 {
                let location = coder.decodeInteger(forKey: "NSLocation")
                let length = coder.decodeInteger(forKey: "NSLength")
                if location >= 0 && length < -location {
                    fatalError("NSIndexSet.init(coder:): the range must end at or above zero")
                }
                guard appendDecoded(location: location, length: length) else {
                    coder.failWithError(codingError())
                    return nil
                }
            } else if count > 1 {
                guard coder.containsValue(forKey: "NSRangeData"),
                      let object = coder.decodeObject(of: NSData.self, forKey: "NSRangeData"),
                      unpack(object as Data, count: count) else {
                    coder.failWithError(codingError())
                    return nil
                }
            }
        }
        // R8. Merge before counting. Overlap can make the sum of input lengths overflow.
        if zip(ranges, ranges.dropFirst()).contains(where: { $0.upperBound >= $1.lowerBound }) {
            var normalized: [Range<Int>] = []
            for range in ranges.sorted(by: { $0.lowerBound < $1.lowerBound }) {
                normalized.insertRange(range)
            }
            ranges = normalized
        }
    }

    private func appendDecoded(location: Int, length: Int) -> Bool {
        let range = NSRange(location: location, length: length)
        if length > 0 {
            ranges.append(NSIndexSet.span(of: range, member: "NSIndexSet.init(coder:)"))
        } else if length < 0 {
            guard location >= 0, location + length >= 0 else { return false }
            if location + length <= UInt64.bitWidth {
                ranges.append(.runInWord(location: location, length: length))
            } else {
                wrapped.append(range)
            }
        }
        return true
    }

    private func unpack(_ data: Data, count: Int) -> Bool {
        guard count <= data.count / 2 else { return false }
        var bytes = data.makeIterator()
        func read() -> Int? {
            var bits: UInt = 0
            for shift in stride(from: 0, to: UInt.bitWidth, by: 7) {
                guard let byte = bytes.next() else { return nil }
                let payload = UInt(byte & 0x7f)
                guard payload <= UInt.max >> shift else { return nil }
                bits |= payload << shift
                if byte < 0x80 { return Int(bitPattern: bits) }
            }
            return nil
        }

        for _ in 0..<count {
            guard let location = read(), let length = read(),
                  appendDecoded(location: location, length: length) else { return false }
        }
        return bytes.next() == nil
    }

    @objc(encodeWithCoder:)
    open func encode(with coder: NSCoder) {
        let snapshot = records
        // R5. Each field is one unsigned int, including the range count.
        if !coder.allowsKeyedCoding {
            func write(_ value: Int) {
                var field = UInt32(truncatingIfNeeded: value)
                coder.encodeValue(ofObjCType: "I", at: &field)
            }
            write(snapshot.count)
            for range in snapshot {
                write(range.location)
                write(range.length)
            }
            return
        }

        // R1–R4, R6. Only multiple ranges have a packed data object.
        coder.encode(snapshot.count, forKey: "NSRangeCount")
        if snapshot.count == 1 {
            coder.encode(snapshot[0].location, forKey: "NSLocation")
            coder.encode(snapshot[0].length, forKey: "NSLength")
        } else if snapshot.count > 1 {
            var data = Data()
            func write(_ value: Int) {
                var bits = UInt(bitPattern: value)
                while bits >= 0x80 {
                    data.append(UInt8(truncatingIfNeeded: bits) | 0x80)
                    bits >>= 7
                }
                data.append(UInt8(bits))
            }
            for range in snapshot {
                write(range.location)
                write(range.length)
            }
            coder.encode(NSMutableData(data: data), forKey: "NSRangeData")
        }
    }

    @objc(initWithIndex:)
    public convenience init(index value: Int) {
        NSIndexSet.requireBelowNotFound(value, member: "NSIndexSet.init(index:)")
        self.init(normalizedRanges: [value..<(value + 1)])
    }

    // Querying

    @objc(containsIndex:)
    open func contains(_ value: Int) -> Bool {
        let i = ranges.firstRange(endingAfter: value)
        return i < ranges.count && ranges[i].contains(value)
    }

    @objc(containsIndexes:)
    open func contains(_ indexSet: IndexSet) -> Bool {
        indexSet.ranges.allSatisfy(holds)
    }

    /// Q3: a range of no index is not contained.
    @objc(containsIndexesInRange:)
    open func contains(in range: NSRange) -> Bool {
        holds(NSIndexSet.window(of: range))
    }

    @objc(intersectsIndexesInRange:)
    open func intersects(in range: NSRange) -> Bool {
        !ranges.clipped(to: NSIndexSet.window(of: range)).isEmpty
    }

    @objc
    open var count: Int {
        let total = ranges.reduce(0) { $0 &+ ($1.upperBound &- $1.lowerBound) }
        return wrapped.reduce(total) { $0 &+ $1.length }
    }

    @objc(countOfIndexesInRange:)
    open func countOfIndexes(in range: NSRange) -> Int {
        ranges.clipped(to: NSIndexSet.window(of: range)).reduce(0) { $0 + $1.count }
    }

    @objc(isEqualToIndexSet:)
    open func isEqual(to indexSet: IndexSet) -> Bool {
        wrapped.isEmpty && ranges == indexSet.ranges
    }

    // Neighbours (D14, D15, N1 to N4)

    @objc
    open var firstIndex: Int {
        ranges.first?.lowerBound ?? NSNotFound
    }

    @objc
    open var lastIndex: Int {
        ranges.last.map { $0.upperBound - 1 } ?? NSNotFound
    }

    /// N2: the argument less one wraps, so `Int.min` asks for the last index.
    @objc(indexLessThanIndex:)
    open func indexLessThanIndex(_ value: Int) -> Int {
        indexLessThanOrEqual(to: value &- 1)
    }

    @objc(indexLessThanOrEqualToIndex:)
    open func indexLessThanOrEqual(to value: Int) -> Int {
        let i = ranges.firstRange(endingAfter: value)
        if i < ranges.count && ranges[i].lowerBound <= value {
            return value
        }
        return i > 0 ? ranges[i - 1].upperBound - 1 : NSNotFound
    }

    @objc(indexGreaterThanOrEqualToIndex:)
    open func indexGreaterThanOrEqual(to value: Int) -> Int {
        let i = ranges.firstRange(endingAfter: value)
        return i < ranges.count ? Swift.max(value, ranges[i].lowerBound) : NSNotFound
    }

    @objc(indexGreaterThanIndex:)
    open func indexGreaterThanIndex(_ value: Int) -> Int {
        indexGreaterThanOrEqual(to: value &+ 1)
    }

    // Block searches (D17 to D19, S1 to S6)

    open func index(passingTest predicate: (Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Int {
        index(in: nil, options: [], passingTest: predicate)
    }

    open func indexes(passingTest predicate: (Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> IndexSet {
        indexes(in: nil, options: [], passingTest: predicate)
    }

    open func index(options opts: NSEnumerationOptions = [], passingTest predicate: (Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Int {
        index(in: nil, options: opts, passingTest: predicate)
    }

    open func indexes(options opts: NSEnumerationOptions = [], passingTest predicate: (Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> IndexSet {
        indexes(in: nil, options: opts, passingTest: predicate)
    }

    open func index(in range: NSRange, options opts: NSEnumerationOptions = [], passingTest predicate: (Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Int {
        index(in: NSIndexSet.window(of: range), options: opts, passingTest: predicate)
    }

    open func indexes(in range: NSRange, options opts: NSEnumerationOptions = [], passingTest predicate: (Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> IndexSet {
        indexes(in: NSIndexSet.window(of: range), options: opts, passingTest: predicate)
    }

    /// S2, S5: the first index that passes in the order of the walk; the walk ends there.
    private func index(in window: Range<Int>?, options opts: NSEnumerationOptions, passingTest predicate: (Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Int {
        var found = NSNotFound
        walk(window, opts) { value, stop in
            if predicate(value, stop) {
                found = value
                stop.pointee = true
            }
        }
        return found
    }

    /// S3: an index that passes in the call that sets the stop flag is in the result.
    private func indexes(in window: Range<Int>?, options opts: NSEnumerationOptions, passingTest predicate: (Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> IndexSet {
        var passed: [Int] = []
        walk(window, opts) { value, stop in
            if predicate(value, stop) {
                passed.append(value)
            }
        }
        if opts.contains(.reverse) {
            passed.reverse()
        }
        var result: [Range<Int>] = []
        for value in passed {
            if let last = result.last, last.upperBound == value {
                result[result.count - 1] = last.lowerBound..<(value + 1)
            } else {
                result.append(value..<(value + 1))
            }
        }
        return IndexSet(normalizedRanges: result)
    }

    // Enumerating (D21, D22, E1 to E9)

    open func enumerateRanges(in range: NSRange, options opts: NSEnumerationOptions = [], using block: (NSRange, UnsafeMutablePointer<ObjCBool>) -> Void) {
        enumerateRanges(in: NSIndexSet.window(of: range), options: opts, using: block)
    }

    open func enumerateRanges(_ block: (NSRange, UnsafeMutablePointer<ObjCBool>) -> Void) {
        enumerateRanges(in: nil, options: [], using: block)
    }

    open func enumerateRanges(options opts: NSEnumerationOptions = [], using block: (NSRange, UnsafeMutablePointer<ObjCBool>) -> Void) {
        enumerateRanges(in: nil, options: opts, using: block)
    }

    /// X3: the walk covers the ranges as they were when it began.
    private func enumerateRanges(in window: Range<Int>?, options opts: NSEnumerationOptions, using block: (NSRange, UnsafeMutablePointer<ObjCBool>) -> Void) {
        // R10. An unsigned walk cannot start above NSNotFound.
        let parts = window.map { bounds in
            ranges.clipped(to: bounds).map { NSRange(location: $0.lowerBound, length: $0.count) }
        } ?? records
        if wrapped.contains(where: { $0.location < 0 }) { return }
        var stop = ObjCBool(false)
        withUnsafeMutablePointer(to: &stop) { flag in
            for part in opts.contains(.reverse) ? Array(parts.reversed()) : parts {
                block(part, flag)
                if flag.pointee.boolValue { return }
            }
        }
    }

    open func enumerate(_ block: (Int, UnsafeMutablePointer<ObjCBool>) -> Void) {
        walk(nil, [], block)
    }

    open func enumerate(options opts: NSEnumerationOptions = [], using block: (Int, UnsafeMutablePointer<ObjCBool>) -> Void) {
        walk(nil, opts, block)
    }

    open func enumerate(in range: NSRange, options opts: NSEnumerationOptions = [], using block: (Int, UnsafeMutablePointer<ObjCBool>) -> Void) {
        walk(NSIndexSet.window(of: range), opts, block)
    }

    /// Calls `block` with each index of the set in `window` (all for nil), upward or, with
    /// `.reverse`, downward, until it sets the stop flag; the set as it was when the walk began.
    private func walk(_ window: Range<Int>?, _ opts: NSEnumerationOptions, _ block: (Int, UnsafeMutablePointer<ObjCBool>) -> Void) {
        let parts = ranges.clipped(to: window)
        let reverse = opts.contains(.reverse)
        var stop = ObjCBool(false)
        withUnsafeMutablePointer(to: &stop) { flag in
            for part in reverse ? Array(parts.reversed()) : parts {
                if reverse {
                    for value in part.reversed() {
                        block(value, flag)
                        if flag.pointee.boolValue { return }
                    }
                } else {
                    for value in part {
                        block(value, flag)
                        if flag.pointee.boolValue { return }
                    }
                }
            }
        }
    }

    // Filling a buffer (D25, G1 to G6)

    /// The range left is the part of the given one above the last index copied; it stays as
    /// it was when nothing is copied. A count below 1 copies nothing.
    @objc(getIndexes:maxCount:inIndexRange:)
    open func getIndexes(_ indexBuffer: UnsafeMutablePointer<Int>, maxCount bufferSize: Int, inIndexRange range: NSRangePointer?) -> Int {
        let window = range.map { NSIndexSet.window(of: $0.pointee) }
        var copied = 0
        fill: for part in ranges.clipped(to: window) {
            for value in part {
                if copied >= bufferSize { break fill }
                indexBuffer[copied] = value
                copied += 1
            }
        }
        if copied > 0, let range, let window {
            let next = indexBuffer[copied - 1] + 1
            range.pointee = NSRange(location: next, length: window.upperBound - next)
        }
        return copied
    }

    // Equality, hash, copying (P1 to P6, C5, M8)

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSIndexSet else {
            return false
        }
        return ranges == other.ranges && wrapped == other.wrapped
    }

    /// Made of the ranges alone, so that two sets that are equal have one hash.
    open override var hash: Int {
        var hash: UInt = 14_695_981_039_346_656_037
        for bound in ranges.flatMap({ [$0.lowerBound, $0.upperBound] }) {
            hash = (hash ^ UInt(bitPattern: bound)) &* 1_099_511_628_211
        }
        return Int(bitPattern: hash)
    }

    /// An immutable set is its own copy (C5, P3).
    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any {
        self
    }

    @objc(mutableCopyWithZone:)
    open func mutableCopy(with zone: NSZone? = nil) -> Any {
        let result = NSMutableIndexSet(normalizedRanges: ranges)
        result.wrapped = wrapped
        return result
    }

    // Text (T1 to T4)

    internal func describe() -> String {
        let head = String._unconditionallyBridgeFromObjectiveC(Foundation.describe(self))
        if ranges.isEmpty {
            return head + "(no indexes)"
        }
        let runs = ranges.map { $0.count == 1 ? "\($0.lowerBound)" : "\($0.lowerBound)-\($0.upperBound - 1)" }
        return head + "[number of indexes: \(count) (in \(ranges.count) ranges), indexes: (\(runs.joined(separator: " ")))]"
    }

    // Helpers

    /// The indexes of a range argument: none for a length below 1, and up to the largest
    /// integer where the end does not fit.
    internal static func window(of range: NSRange) -> Range<Int> {
        if range.length <= 0 {
            return range.location..<range.location
        }
        let (end, overflow) = range.location.addingReportingOverflow(range.length)
        return range.location..<(overflow ? Int.max : end)
    }

    /// The indexes of a range to store: its end must not pass NSNotFound ("Ended the process", C3).
    internal static func span(of range: NSRange, member: String) -> Range<Int> {
        if range.length <= 0 {
            return range.location..<range.location
        }
        let (end, overflow) = range.location.addingReportingOverflow(range.length)
        if overflow {
            fatalError("\(member): the range must end at or below NSNotFound")
        }
        return range.location..<end
    }

    /// "Ended the process", C2 and M1.
    internal static func requireBelowNotFound(_ value: Int, member: String) {
        if value >= NSNotFound {
            fatalError("\(member): the index must be less than NSNotFound")
        }
    }

    /// Whether every index of `range` is in the set; never for an empty range.
    private func holds(_ range: Range<Int>) -> Bool {
        if range.isEmpty { return false }
        let i = ranges.firstRange(endingAfter: range.lowerBound)
        return i < ranges.count && ranges[i].lowerBound <= range.lowerBound && range.upperBound <= ranges[i].upperBound
    }
}

extension NSIndexSet {
    /// I4: the count itself.
    @nonobjc
    public var underestimatedCount: Int {
        count
    }
}

@_cdecl("_NashiIndexSetDescription")
internal func indexSetDescription(_ set: NSIndexSet) -> NSString {
    set.describe()._bridgeToObjectiveC()
}

@objc(NSMutableIndexSet)
open class NSMutableIndexSet: NSIndexSet {
    // docs/spec/Foundation/NSCoding.md, Y15. The concrete class opts in to secure decoding.
    open override class var supportsSecureCoding: Bool { true }

    @objc(addIndex:)
    open func add(_ value: Int) {
        NSIndexSet.requireBelowNotFound(value, member: "NSMutableIndexSet.add(_:)")
        ranges.insertRange(value..<(value + 1))
    }

    @objc(addIndexes:)
    open func add(_ indexSet: IndexSet) {
        for range in indexSet.ranges {
            ranges.insertRange(range)
        }
    }

    @objc(addIndexesInRange:)
    open func add(in range: NSRange) {
        let span = NSIndexSet.span(of: range, member: "NSMutableIndexSet.add(in:)")
        // R10, IndexSet.md "Negative locations and lengths".
        if span.lowerBound < 0, !span.isEmpty, span.upperBound >= 0 {
            if span.upperBound <= UInt64.bitWidth, ranges.lieInOneWord, wrapped.isEmpty {
                ranges.insertRange(.runInWord(location: range.location, length: range.length))
            } else {
                wrapped.append(range)
            }
        } else {
            ranges.insertRange(span)
        }
    }

    /// NSNotFound is never stored, so there is nothing to remove there (M4).
    @objc(removeIndex:)
    open func remove(_ value: Int) {
        if value < NSNotFound {
            ranges.removeRange(value..<(value + 1))
        }
    }

    @objc(removeIndexes:)
    open func remove(_ indexSet: IndexSet) {
        for range in indexSet.ranges {
            ranges.removeRange(range)
        }
    }

    @objc
    open func removeAllIndexes() {
        ranges.removeAll()
        wrapped.removeAll()
    }

    @objc(removeIndexesInRange:)
    open func remove(in range: NSRange) {
        ranges.removeRange(NSIndexSet.window(of: range))
    }

    /// D27, H1 to H6: a negative start moves nothing; a left shift first removes the stretch
    /// of its length below the start, and an index it would move below 0 is dropped; no moved
    /// index may reach NSNotFound ("Ended the process", H4).
    @objc(shiftIndexesStartingAtIndex:by:)
    open func shiftIndexesStarting(at index: Int, by delta: Int) {
        if delta == 0 || index < 0 { return }
        if delta < 0 {
            ranges.removeRange((index + delta)..<index)
        }
        var kept: [Range<Int>] = []
        var moved: [Range<Int>] = []
        for r in ranges {
            if r.upperBound <= index {
                kept.append(r)
            } else {
                moved.append(Swift.max(r.lowerBound, index)..<r.upperBound)
                if r.lowerBound < index {
                    kept.append(r.lowerBound..<index)
                }
            }
        }
        if delta > 0, let top = moved.last, top.upperBound > NSNotFound - delta {
            fatalError("NSMutableIndexSet.shiftIndexesStarting(at:by:): no index may be moved to NSNotFound or past it")
        }
        ranges = kept
        for r in moved {
            ranges.insertRange(Swift.max(r.lowerBound + delta, 0)..<Swift.max(r.upperBound + delta, 0))
        }
    }

    /// The copy of a mutable set is an immutable set of its indexes (C5, P3).
    @objc(copyWithZone:)
    open override func copy(with zone: NSZone? = nil) -> Any {
        let result = NSIndexSet(normalizedRanges: ranges)
        result.wrapped = wrapped
        return result
    }
}
