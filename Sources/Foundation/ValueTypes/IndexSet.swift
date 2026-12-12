// SPDX-License-Identifier: Apache-2.0
// The value type IndexSet with IndexSet.Index and IndexSet.RangeView, written from
// https://developer.apple.com/documentation/foundation/indexset, the pages of its members and
// the oracle answers of docs/spec/Foundation/IndexSet.md (each symbol's page is in
// api-docs/Foundation.json). swift-foundation does not hold this type, so the module
// Foundation declares it itself.
// The conformance to ReferenceConvertible and the bridge are in IndexSets/IndexSetBridging.swift.
//
// The set is held as a list of ranges, the one the range view, every index, `first`, `last`,
// `count`, `contains(_:)`, the searches and the encoding read (memo, "Ranges inside the set").
// Every member but the two `insert` forms and the union keeps it as the maximal ranges, neither
// overlapping nor adjacent, in the order of their lower bounds read as unsigned; those place a
// range by the rule the oracle showed for negative bounds (memo, "Negative locations and lengths"). The ranges are
// those of an immutable NSIndexSet that no one changes, the object the set bridges to; a change
// of the set makes a new one, and every empty set holds the same one
// (docs/spec/Foundation/NSIndexSet.md, B2, B9).

public struct IndexSet: SetAlgebra, BidirectionalCollection, Hashable, Codable, ExpressibleByArrayLiteral,
                        CustomStringConvertible, CustomDebugStringConvertible, CustomReflectable, @unchecked Sendable {
    public typealias Element = Int
    public typealias ArrayLiteralElement = Int

    /// A position in the set: the element, the range that holds it, that range's position and
    /// the number of ranges. `endIndex` is the upper bound of the last range, held in that range.
    public struct Index: Comparable, CustomStringConvertible, Sendable {
        let value: Int
        let extent: Range<Int>
        let rangeIndex: Int
        let rangeCount: Int

        public var description: String {
            "index \(value) in a range of \(extent) [range #\(rangeIndex + 1)/\(rangeCount)]"
        }

        public static func == (lhs: IndexSet.Index, rhs: IndexSet.Index) -> Bool {
            lhs.value == rhs.value
        }

        public static func < (lhs: IndexSet.Index, rhs: IndexSet.Index) -> Bool {
            lhs.value < rhs.value
        }

        public static func <= (lhs: IndexSet.Index, rhs: IndexSet.Index) -> Bool {
            lhs.value <= rhs.value
        }

        public static func > (lhs: IndexSet.Index, rhs: IndexSet.Index) -> Bool {
            lhs.value > rhs.value
        }

        public static func >= (lhs: IndexSet.Index, rhs: IndexSet.Index) -> Bool {
            lhs.value >= rhs.value
        }
    }

    public struct RangeView: Equatable, BidirectionalCollection, Sendable {
        public typealias Index = Int

        let ranges: [Range<Int>]
        public let startIndex: IndexSet.RangeView.Index
        public let endIndex: IndexSet.RangeView.Index

        init(_ ranges: [Range<Int>]) {
            self.ranges = ranges
            startIndex = 0
            endIndex = ranges.count
        }

        public subscript(index: IndexSet.RangeView.Index) -> Range<IndexSet.Element> {
            ranges[index]
        }

        public subscript(bounds: Range<IndexSet.RangeView.Index>) -> Slice<IndexSet.RangeView> {
            Slice(base: self, bounds: bounds)
        }

        public func index(after i: IndexSet.RangeView.Index) -> IndexSet.RangeView.Index {
            i + 1
        }

        public func index(before i: IndexSet.RangeView.Index) -> IndexSet.RangeView.Index {
            i - 1
        }

        public func makeIterator() -> IndexingIterator<IndexSet.RangeView> {
            IndexingIterator(_elements: self)
        }

        public static func == (lhs: IndexSet.RangeView, rhs: IndexSet.RangeView) -> Bool {
            lhs.ranges == rhs.ranges
        }
    }

    internal let storage: NSIndexSet

    /// The one empty set, which is never changed.
    nonisolated(unsafe) private static let none = NSIndexSet()

    /// The list of ranges as held.
    internal var ranges: [Range<Int>] {
        get { storage.ranges }
        set { self = IndexSet(normalizedRanges: newValue) }
    }

    /// The members as maximal ranges ascending; setting them holds them in the order of their
    /// lower bounds read as unsigned, so those that start below 0 come last.
    private var members: [Range<Int>] {
        get {
            let list = ranges
            if zip(list, list.dropFirst()).allSatisfy({ $0.upperBound < $1.lowerBound }) {
                return list
            }
            var result: [Range<Int>] = []
            for r in list.sorted(by: { $0.lowerBound < $1.lowerBound }) {
                result.insertRange(r)
            }
            return result
        }
        set {
            let split = newValue.firstIndex { $0.lowerBound >= 0 } ?? newValue.count
            ranges = Array(newValue[split...] + newValue[..<split])
        }
    }

    internal init(storage: NSIndexSet) {
        self.storage = storage
    }

    internal init(normalizedRanges: [Range<Int>]) {
        storage = normalizedRanges.isEmpty ? IndexSet.none : NSIndexSet(normalizedRanges: normalizedRanges)
    }

    // Creating

    public init() {
        self.init(normalizedRanges: [])
    }

    public init(integer: IndexSet.Element) {
        self.init(normalizedRanges: [integer..<(integer + 1)])
    }

    public init(integersIn range: Range<IndexSet.Element>) {
        self.init(normalizedRanges: range.isEmpty ? [] : [range])
    }

    public init<R>(integersIn range: R) where R: RangeExpression, R.Bound == Int {
        self.init(integersIn: IndexSet.bounded(range))
    }

    @available(iOS 18.0, macOS 15.0, tvOS 18.0, watchOS 11.0, *)
    public init?(integersIn indices: RangeSet<Int>) {
        if indices.ranges.contains(where: { $0.lowerBound < 0 }) {
            return nil
        }
        self.init()
        for range in indices.ranges {
            insert(integersIn: range)
        }
    }

    public init(arrayLiteral elements: Int...) {
        self.init()
        for element in elements {
            insert(element)
        }
    }

    private enum CodingKeys: String, CodingKey {
        case indexes
    }

    private enum RangeCodingKeys: String, CodingKey {
        case location
        case length
    }

    public init(from decoder: any Decoder) throws {
        self.init()
        let container = try decoder.container(keyedBy: CodingKeys.self)
        var list = try container.nestedUnkeyedContainer(forKey: .indexes)
        while !list.isAtEnd {
            let item = try list.nestedContainer(keyedBy: RangeCodingKeys.self)
            let location = try item.decode(Int.self, forKey: .location)
            let length = try item.decode(Int.self, forKey: .length)
            insert(integersIn: location..<(location + length))
        }
    }

    // Counting and ends

    public var count: Int {
        ranges.reduce(0) { $0 + $1.count }
    }

    public var first: IndexSet.Element? {
        ranges.first?.lowerBound
    }

    public var last: IndexSet.Element? {
        ranges.last.map { $0.upperBound - 1 }
    }

    public var isEmpty: Bool {
        ranges.isEmpty
    }

    public func count(in range: Range<IndexSet.Element>) -> Int {
        let ranges = members
        var total = 0
        for i in ranges.firstRange(endingAfter: range.lowerBound)..<ranges.count {
            let r = ranges[i]
            if r.lowerBound >= range.upperBound { break }
            total += r.clamped(to: range).count
        }
        return total
    }

    public func count<R>(in range: R) -> Int where R: RangeExpression, R.Bound == Int {
        count(in: IndexSet.bounded(range))
    }

    // Indexes

    public var startIndex: IndexSet.Index {
        guard let r = ranges.first else {
            return Index(value: 0, extent: 0..<0, rangeIndex: -1, rangeCount: 0)
        }
        return Index(value: r.lowerBound, extent: r, rangeIndex: 0, rangeCount: ranges.count)
    }

    public var endIndex: IndexSet.Index {
        guard let r = ranges.last else {
            return startIndex
        }
        return Index(value: r.upperBound, extent: r, rangeIndex: ranges.count - 1, rangeCount: ranges.count)
    }

    public subscript(index: IndexSet.Index) -> IndexSet.Element {
        index.value
    }

    public func index(after i: IndexSet.Index) -> IndexSet.Index {
        if i.value + 1 < i.extent.upperBound || i.rangeIndex + 1 >= ranges.count {
            return Index(value: i.value + 1, extent: i.extent, rangeIndex: i.rangeIndex, rangeCount: i.rangeCount)
        }
        let next = ranges[i.rangeIndex + 1]
        return Index(value: next.lowerBound, extent: next, rangeIndex: i.rangeIndex + 1, rangeCount: ranges.count)
    }

    public func index(before i: IndexSet.Index) -> IndexSet.Index {
        if i.value > i.extent.lowerBound || i.rangeIndex <= 0 {
            return Index(value: i.value - 1, extent: i.extent, rangeIndex: i.rangeIndex, rangeCount: i.rangeCount)
        }
        let previous = ranges[i.rangeIndex - 1]
        return Index(value: previous.upperBound - 1, extent: previous, rangeIndex: i.rangeIndex - 1,
                     rangeCount: ranges.count)
    }

    public func formIndex(after i: inout IndexSet.Index) {
        i = index(after: i)
    }

    public func formIndex(before i: inout IndexSet.Index) {
        i = index(before: i)
    }

    public func indexRange(in range: Range<IndexSet.Element>) -> Range<IndexSet.Index> {
        let lower = index(atOrAfter: range.lowerBound)
        let upper = index(atOrAfter: range.upperBound)
        return lower..<upper
    }

    public func indexRange<R>(in range: R) -> Range<IndexSet.Index> where R: RangeExpression, R.Bound == Int {
        indexRange(in: IndexSet.bounded(range))
    }

    public func makeIterator() -> IndexingIterator<IndexSet> {
        IndexingIterator(_elements: self)
    }

    // Set algebra

    /// The set of more ranges is copied and each range of the other is inserted into it, the
    /// other set taking the part of the copy when the two have as many ranges ([OvI], memo,
    /// "Negative locations and lengths").
    public func union(_ other: IndexSet) -> IndexSet {
        let sparse = ranges.count > other.ranges.count
        var result = sparse ? self : other
        let dense = sparse ? other : self
        for r in dense.ranges {
            result.insert(integersIn: r)
        }
        return result
    }

    public func intersection(_ other: IndexSet) -> IndexSet {
        let ranges = members
        let otherRanges = other.members
        var result: [Range<Int>] = []
        var i = 0
        var j = 0
        while i < ranges.count && j < otherRanges.count {
            let a = ranges[i]
            let b = otherRanges[j]
            let common = a.clamped(to: b)
            if !common.isEmpty {
                result.append(common)
            }
            if a.upperBound < b.upperBound {
                i += 1
            } else {
                j += 1
            }
        }
        var set = IndexSet()
        set.members = result
        return set
    }

    public func symmetricDifference(_ other: IndexSet) -> IndexSet {
        var result = union(other)
        for r in intersection(other).members {
            result.remove(integersIn: r)
        }
        return result
    }

    public mutating func formUnion(_ other: IndexSet) {
        self = union(other)
    }

    public mutating func formIntersection(_ other: IndexSet) {
        self = intersection(other)
    }

    public mutating func formSymmetricDifference(_ other: IndexSet) {
        self = symmetricDifference(other)
    }

    // Inserting and removing

    /// The oracle answers `inserted` true for a member already present as for a new one
    /// (memo, "Results the pages do not describe").
    @discardableResult
    public mutating func insert(_ integer: IndexSet.Element) -> (inserted: Bool, memberAfterInsert: IndexSet.Element) {
        ranges.place(integer..<(integer + 1))
        return (true, integer)
    }

    /// A range that ends at 64 or below, given to a set whose members all lie in 0..<64, is
    /// added as its run within one 64-bit word; any other is placed as given. A range whose
    /// length does not fit in `Int`, and a non-empty range that ends below 0, end the process
    /// (memo, "Negative locations and lengths" and "Ended the process").
    public mutating func insert(integersIn range: Range<IndexSet.Element>) {
        if range.upperBound.subtractingReportingOverflow(range.lowerBound).overflow {
            fatalError("IndexSet.insert(integersIn:): the length of the range must fit in Int")
        }
        if range.isEmpty { return }
        if range.upperBound < 0 {
            fatalError("IndexSet.insert(integersIn:): a non-empty range must end at 0 or above")
        }
        ranges.place(range.upperBound <= 64 && ranges.lieInOneWord ? range.runInWord : range)
    }

    public mutating func insert<R>(integersIn range: R) where R: RangeExpression, R.Bound == Int {
        insert(integersIn: IndexSet.bounded(range))
    }

    /// The oracle answers the given integer for a new member as for a present one.
    @discardableResult
    public mutating func update(with integer: IndexSet.Element) -> IndexSet.Element? {
        insert(integer)
        return integer
    }

    @discardableResult
    public mutating func remove(_ integer: IndexSet.Element) -> IndexSet.Element? {
        guard contains(integer) else { return nil }
        remove(integersIn: integer..<(integer + 1))
        return integer
    }

    public mutating func remove(integersIn range: Range<IndexSet.Element>) {
        if range.isEmpty { return }
        var result = members
        result.removeRange(range)
        members = result
    }

    public mutating func remove(integersIn range: ClosedRange<IndexSet.Element>) {
        remove(integersIn: Range(range))
    }

    public mutating func removeAll() {
        ranges.removeAll()
    }

    // Membership

    /// The search of the integer searches (memo, "Negative locations and lengths").
    public func contains(_ integer: IndexSet.Element) -> Bool {
        search(integer).found
    }

    public func contains(integersIn indexSet: IndexSet) -> Bool {
        indexSet.members.allSatisfy { contains(integersIn: $0) }
    }

    /// An empty range is not contained (memo, `contains_range_empty`).
    public func contains(integersIn range: Range<IndexSet.Element>) -> Bool {
        if range.isEmpty { return false }
        let ranges = members
        let i = ranges.firstRange(endingAfter: range.lowerBound)
        return i < ranges.count && ranges[i].lowerBound <= range.lowerBound && range.upperBound <= ranges[i].upperBound
    }

    public func contains<R>(integersIn range: R) -> Bool where R: RangeExpression, R.Bound == Int {
        contains(integersIn: IndexSet.bounded(range))
    }

    public func intersects(integersIn range: Range<IndexSet.Element>) -> Bool {
        if range.isEmpty { return false }
        let ranges = members
        let i = ranges.firstRange(endingAfter: range.lowerBound)
        return i < ranges.count && ranges[i].lowerBound < range.upperBound
    }

    public func intersects<R>(integersIn range: R) -> Bool where R: RangeExpression, R.Bound == Int {
        intersects(integersIn: IndexSet.bounded(range))
    }

    // Finding: each search returns the nearest member (memo, "Results the pages do not describe"),
    // by the search of `contains(_:)` over the list as held (memo, "Negative locations and
    // lengths"). Read as unsigned, no index lies above `NSNotFound - 1` or below 0.

    public func integerGreaterThan(_ integer: IndexSet.Element) -> IndexSet.Element? {
        UInt(bitPattern: integer) >= UInt(NSNotFound - 1) ? nil : integerGreaterThanOrEqualTo(integer + 1)
    }

    public func integerGreaterThanOrEqualTo(_ integer: IndexSet.Element) -> IndexSet.Element? {
        let result = search(integer)
        if result.found { return integer }
        return result.low < ranges.count ? ranges[result.low].lowerBound : nil
    }

    public func integerLessThan(_ integer: IndexSet.Element) -> IndexSet.Element? {
        integer == 0 ? nil : integerLessThanOrEqualTo(integer &- 1)
    }

    public func integerLessThanOrEqualTo(_ integer: IndexSet.Element) -> IndexSet.Element? {
        let result = search(integer)
        if result.found { return integer }
        return result.high >= 0 ? ranges[result.high].upperBound - 1 : nil
    }

    /// A binary search of the list as held, each range read as its first and last integer taken
    /// as unsigned: whether a range holds the integer, and else the positions the search ended
    /// between (memo, "Negative locations and lengths").
    private func search(_ integer: IndexSet.Element) -> (found: Bool, low: Int, high: Int) {
        let ranges = ranges
        let value = UInt(bitPattern: integer)
        var low = 0
        var high = ranges.count - 1
        while low <= high {
            let mid = (low + high) / 2
            if value < UInt(bitPattern: ranges[mid].lowerBound) {
                high = mid - 1
            } else if value > UInt(bitPattern: ranges[mid].upperBound - 1) {
                low = mid + 1
            } else {
                return (true, low, high)
            }
        }
        return (false, low, high)
    }

    // Selecting: the predicate sees the members in ascending order, once each.

    public func filteredIndexSet(includeInteger: (IndexSet.Element) throws -> Bool) rethrows -> IndexSet {
        var result = IndexSet()
        for r in members {
            for member in r where try includeInteger(member) {
                result.insert(member)
            }
        }
        return result
    }

    public func filteredIndexSet(in range: Range<IndexSet.Element>, includeInteger: (IndexSet.Element) throws -> Bool) rethrows -> IndexSet {
        try intersection(IndexSet(integersIn: range)).filteredIndexSet(includeInteger: includeInteger)
    }

    public func filteredIndexSet(in range: ClosedRange<IndexSet.Element>, includeInteger: (IndexSet.Element) throws -> Bool) rethrows -> IndexSet {
        try filteredIndexSet(in: Range(range), includeInteger: includeInteger)
    }

    // Shifting

    /// A negative amount first removes the members of the stretch of that length just below the
    /// start (memo, "Shifting").
    public mutating func shift(startingAt integer: IndexSet.Element, by delta: Int) {
        if delta == 0 || isEmpty { return }
        if delta < 0 {
            remove(integersIn: (integer + delta)..<integer)
        }
        var kept: [Range<Int>] = []
        var moved: [Range<Int>] = []
        for r in members {
            if r.upperBound <= integer {
                kept.append(r)
            } else if r.lowerBound >= integer {
                moved.append((r.lowerBound + delta)..<(r.upperBound + delta))
            } else {
                kept.append(r.lowerBound..<integer)
                moved.append((integer + delta)..<(r.upperBound + delta))
            }
        }
        for r in moved {
            kept.insertRange(r)
        }
        members = kept
    }

    // Range view

    public var rangeView: IndexSet.RangeView {
        RangeView(ranges)
    }

    /// The view of the members inside the range, the ranges it cuts through clipped to it.
    public func rangeView(of range: Range<IndexSet.Element>) -> IndexSet.RangeView {
        intersection(IndexSet(integersIn: range)).rangeView
    }

    public func rangeView<R>(of range: R) -> IndexSet.RangeView where R: RangeExpression, R.Bound == Int {
        rangeView(of: IndexSet.bounded(range))
    }

    // Requirements of the conformances

    public var description: String {
        "\(count) indexes"
    }

    public var debugDescription: String {
        description
    }

    public var customMirror: Mirror {
        Mirror(self, children: ["ranges": ranges], displayStyle: .struct)
    }

    /// Made of the count and the two ends in either order (memo, "Equality and hash of sets
    /// holding a negative integer").
    public func hash(into hasher: inout Hasher) {
        hasher.combine(wrappingCount)
        if let first, let last {
            hasher.combine(Swift.min(first, last))
            hasher.combine(Swift.max(first, last))
        }
    }

    /// Two lists are compared range by range; a list within 0..<64 equals another one of as many
    /// members also when the runs of both fill the same 64-bit word (memo, "Equality and hash of
    /// sets holding a negative integer").
    public static func == (lhs: IndexSet, rhs: IndexSet) -> Bool {
        let left = lhs.ranges
        let right = rhs.ranges
        if left == right { return true }
        guard left.lieInOneWord || right.lieInOneWord, let leftWord = left.word, let rightWord = right.word else {
            return false
        }
        return leftWord == rightWord && lhs.wrappingCount == rhs.wrappingCount
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        var list = container.nestedUnkeyedContainer(forKey: .indexes)
        for r in ranges {
            var item = list.nestedContainer(keyedBy: RangeCodingKeys.self)
            try item.encode(r.lowerBound, forKey: .location)
            try item.encode(r.count, forKey: .length)
        }
    }

    // Helpers

    /// `count`, wrapping: overlapping ranges can hold more than `Int.max` members in all.
    private var wrappingCount: Int {
        ranges.reduce(0) { $0 &+ $1.count }
    }

    /// A partial range starts at 0 and ends after `Int.max - 1` (memo, "Initializers and partial
    /// ranges").
    private static func bounded<R>(_ range: R) -> Range<Int> where R: RangeExpression, R.Bound == Int {
        range.relative(to: 0..<Int.max)
    }

    /// The index of the first member at or above `value`, or `endIndex`.
    private func index(atOrAfter value: Int) -> Index {
        let i = ranges.firstRange(endingAfter: value)
        guard i < ranges.count else { return endIndex }
        let r = ranges[i]
        return Index(value: Swift.max(value, r.lowerBound), extent: r, rangeIndex: i, rangeCount: ranges.count)
    }
}

extension Range where Bound == Int {
    /// The run of one 64-bit word that stands for a non-empty range ending at 64 or below: from
    /// the lower bound modulo 64, of the length less one modulo 64 plus one integers, cut at 64.
    fileprivate var runInWord: Range<Int> {
        let start = lowerBound & 63
        return start..<Swift.min(64, start + ((count - 1) & 63) + 1)
    }
}

extension Array where Element == Range<Int> {
    fileprivate var lieInOneWord: Bool {
        allSatisfy { $0.lowerBound >= 0 && $0.upperBound <= 64 }
    }

    /// The bits that the runs of the ranges fill, or nil when a range ends past 64.
    fileprivate var word: UInt64? {
        var bits: UInt64 = 0
        for range in self {
            if range.upperBound > 64 { return nil }
            let run = range.runInWord
            bits |= (UInt64.max >> (64 - run.count)) << run.lowerBound
        }
        return bits
    }

    /// Places a range by a binary search on the upper bounds read as unsigned, which settles on
    /// the last range when none reaches the new lower bound; the range goes before or after the
    /// one found, or merges with it and those after it that it reaches, each bound read as
    /// unsigned (memo, "Negative locations and lengths").
    fileprivate mutating func place(_ range: Range<Int>) {
        guard !isEmpty else {
            self = [range]
            return
        }
        var lower = UInt(bitPattern: range.lowerBound)
        var upper = UInt(bitPattern: range.upperBound)
        var low = 0
        var high = count - 1
        while low < high {
            let mid = (low + high) / 2
            if UInt(bitPattern: self[mid].upperBound) < lower {
                low = mid + 1
            } else {
                high = mid
            }
        }
        if upper < UInt(bitPattern: self[low].lowerBound) {
            insert(range, at: low)
            return
        }
        if lower > UInt(bitPattern: self[low].upperBound) {
            insert(range, at: low + 1)
            return
        }
        var end = low
        while end < count && UInt(bitPattern: self[end].lowerBound) <= upper {
            lower = Swift.min(lower, UInt(bitPattern: self[end].lowerBound))
            upper = Swift.max(upper, UInt(bitPattern: self[end].upperBound))
            end += 1
        }
        replaceSubrange(low..<end, with: [Int(bitPattern: lower)..<Int(bitPattern: upper)])
    }
}
