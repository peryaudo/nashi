// SPDX-License-Identifier: Apache-2.0
// The value type IndexSet with IndexSet.Index and IndexSet.RangeView, written from
// https://developer.apple.com/documentation/foundation/indexset, the pages of its members and
// the oracle answers of docs/spec/Foundation/IndexSet.md (each symbol's page is in
// api-docs/Foundation.json). swift-foundation does not hold this type, so the module
// Foundation declares it itself.
// Not declared here: the conformance to ReferenceConvertible and the alias ReferenceType, which
// need the class NSIndexSet (the area Foundation/NSIndexSet).
//
// The set is held as its maximal ranges, ascending, neither overlapping nor adjacent; the
// range view and every index reflect that form (memo, "Ranges inside the set").

public struct IndexSet: SetAlgebra, BidirectionalCollection, Hashable, Codable, ExpressibleByArrayLiteral,
                        CustomStringConvertible, CustomDebugStringConvertible, CustomReflectable, Sendable {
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

    private var ranges: [Range<Int>]

    private init(normalizedRanges: [Range<Int>]) {
        ranges = normalizedRanges
    }

    // Creating

    public init() {
        ranges = []
    }

    public init(integer: IndexSet.Element) {
        ranges = [integer..<(integer + 1)]
    }

    public init(integersIn range: Range<IndexSet.Element>) {
        ranges = range.isEmpty ? [] : [range]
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
            let (end, overflow) = location.addingReportingOverflow(length)
            guard length >= 0, !overflow else {
                throw DecodingError.dataCorruptedError(forKey: .length, in: item,
                                                       debugDescription: "The range does not form a Range<Int>.")
            }
            insert(integersIn: location..<end)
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
        var total = 0
        for i in firstRange(endingAfter: range.lowerBound)..<ranges.count {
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

    public func union(_ other: IndexSet) -> IndexSet {
        var result = self
        result.formUnion(other)
        return result
    }

    public func intersection(_ other: IndexSet) -> IndexSet {
        var result: [Range<Int>] = []
        var i = 0
        var j = 0
        while i < ranges.count && j < other.ranges.count {
            let a = ranges[i]
            let b = other.ranges[j]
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
        return IndexSet(normalizedRanges: result)
    }

    public func symmetricDifference(_ other: IndexSet) -> IndexSet {
        var result = union(other)
        for r in intersection(other).ranges {
            result.remove(integersIn: r)
        }
        return result
    }

    public mutating func formUnion(_ other: IndexSet) {
        for r in other.ranges {
            insert(integersIn: r)
        }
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
        insert(integersIn: integer..<(integer + 1))
        return (true, integer)
    }

    public mutating func insert(integersIn range: Range<IndexSet.Element>) {
        if range.isEmpty { return }
        // The ranges that overlap or touch the new one merge with it.
        var first = firstRange(endingAfter: range.lowerBound)
        if first > 0 && ranges[first - 1].upperBound == range.lowerBound {
            first -= 1
        }
        var end = first
        var lower = range.lowerBound
        var upper = range.upperBound
        while end < ranges.count && ranges[end].lowerBound <= range.upperBound {
            lower = Swift.min(lower, ranges[end].lowerBound)
            upper = Swift.max(upper, ranges[end].upperBound)
            end += 1
        }
        ranges.replaceSubrange(first..<end, with: [lower..<upper])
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
        let first = firstRange(endingAfter: range.lowerBound)
        var end = first
        var kept: [Range<Int>] = []
        while end < ranges.count && ranges[end].lowerBound < range.upperBound {
            let r = ranges[end]
            if r.lowerBound < range.lowerBound {
                kept.append(r.lowerBound..<range.lowerBound)
            }
            if r.upperBound > range.upperBound {
                kept.append(range.upperBound..<r.upperBound)
            }
            end += 1
        }
        ranges.replaceSubrange(first..<end, with: kept)
    }

    public mutating func remove(integersIn range: ClosedRange<IndexSet.Element>) {
        remove(integersIn: Range(range))
    }

    public mutating func removeAll() {
        ranges.removeAll()
    }

    // Membership

    public func contains(_ integer: IndexSet.Element) -> Bool {
        let i = firstRange(endingAfter: integer)
        return i < ranges.count && ranges[i].contains(integer)
    }

    public func contains(integersIn indexSet: IndexSet) -> Bool {
        indexSet.ranges.allSatisfy { contains(integersIn: $0) }
    }

    /// An empty range is not contained (memo, `contains_range_empty`).
    public func contains(integersIn range: Range<IndexSet.Element>) -> Bool {
        if range.isEmpty { return false }
        let i = firstRange(endingAfter: range.lowerBound)
        return i < ranges.count && ranges[i].lowerBound <= range.lowerBound && range.upperBound <= ranges[i].upperBound
    }

    public func contains<R>(integersIn range: R) -> Bool where R: RangeExpression, R.Bound == Int {
        contains(integersIn: IndexSet.bounded(range))
    }

    public func intersects(integersIn range: Range<IndexSet.Element>) -> Bool {
        if range.isEmpty { return false }
        let i = firstRange(endingAfter: range.lowerBound)
        return i < ranges.count && ranges[i].lowerBound < range.upperBound
    }

    public func intersects<R>(integersIn range: R) -> Bool where R: RangeExpression, R.Bound == Int {
        intersects(integersIn: IndexSet.bounded(range))
    }

    // Finding: each search returns the nearest member (memo, "Results the pages do not describe").

    public func integerGreaterThan(_ integer: IndexSet.Element) -> IndexSet.Element? {
        integer == Int.max ? nil : integerGreaterThanOrEqualTo(integer + 1)
    }

    public func integerGreaterThanOrEqualTo(_ integer: IndexSet.Element) -> IndexSet.Element? {
        let i = firstRange(endingAfter: integer)
        return i < ranges.count ? Swift.max(integer, ranges[i].lowerBound) : nil
    }

    public func integerLessThan(_ integer: IndexSet.Element) -> IndexSet.Element? {
        integer == Int.min ? nil : integerLessThanOrEqualTo(integer - 1)
    }

    public func integerLessThanOrEqualTo(_ integer: IndexSet.Element) -> IndexSet.Element? {
        let i = firstRange(endingAfter: integer)
        if i < ranges.count && ranges[i].lowerBound <= integer {
            return integer
        }
        return i > 0 ? ranges[i - 1].upperBound - 1 : nil
    }

    // Selecting: the predicate sees the members in ascending order, once each.

    public func filteredIndexSet(includeInteger: (IndexSet.Element) throws -> Bool) rethrows -> IndexSet {
        var result = IndexSet()
        for r in ranges {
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
        if delta == 0 || ranges.isEmpty { return }
        if delta < 0 {
            remove(integersIn: (integer + delta)..<integer)
        }
        var kept: [Range<Int>] = []
        var moved: [Range<Int>] = []
        for r in ranges {
            if r.upperBound <= integer {
                kept.append(r)
            } else if r.lowerBound >= integer {
                moved.append((r.lowerBound + delta)..<(r.upperBound + delta))
            } else {
                kept.append(r.lowerBound..<integer)
                moved.append((integer + delta)..<(r.upperBound + delta))
            }
        }
        ranges = kept
        for r in moved {
            insert(integersIn: r)
        }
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

    public func hash(into hasher: inout Hasher) {
        hasher.combine(ranges.count)
        for r in ranges {
            hasher.combine(r.lowerBound)
            hasher.combine(r.upperBound)
        }
    }

    public static func == (lhs: IndexSet, rhs: IndexSet) -> Bool {
        lhs.ranges == rhs.ranges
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

    /// A partial range starts at 0 and ends after `Int.max - 1` (memo, "Initializers and partial
    /// ranges").
    private static func bounded<R>(_ range: R) -> Range<Int> where R: RangeExpression, R.Bound == Int {
        range.relative(to: 0..<Int.max)
    }

    /// The position of the first range whose upper bound lies above `value`.
    private func firstRange(endingAfter value: Int) -> Int {
        var low = 0
        var high = ranges.count
        while low < high {
            let mid = (low + high) / 2
            if ranges[mid].upperBound > value {
                high = mid
            } else {
                low = mid + 1
            }
        }
        return low
    }

    /// The index of the first member at or above `value`, or `endIndex`.
    private func index(atOrAfter value: Int) -> Index {
        let i = firstRange(endingAfter: value)
        guard i < ranges.count else { return endIndex }
        let r = ranges[i]
        return Index(value: Swift.max(value, r.lowerBound), extent: r, rangeIndex: i, rangeCount: ranges.count)
    }
}
