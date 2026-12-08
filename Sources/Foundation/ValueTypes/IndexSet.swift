// SPDX-License-Identifier: Apache-2.0
// The value type IndexSet with IndexSet.Index and IndexSet.RangeView, declared from
// https://developer.apple.com/documentation/foundation/indexset and the pages of its members
// (docs/spec/Foundation/IndexSet.md; each symbol's page is in api-docs/Foundation.json).
// swift-foundation does not hold this type, so the module Foundation declares it itself.
// Not declared here: the conformance to ReferenceConvertible and the alias ReferenceType, which
// need the class NSIndexSet (the area Foundation/NSIndexSet).

internal import NashiRuntime

public struct IndexSet: SetAlgebra, BidirectionalCollection, Hashable, Codable, ExpressibleByArrayLiteral,
                        CustomStringConvertible, CustomDebugStringConvertible, CustomReflectable, Sendable {
    public typealias Element = Int
    public typealias ArrayLiteralElement = Int

    public struct Index: Comparable, CustomStringConvertible, Sendable {
        public var description: String {
            nashiUnimplemented("IndexSet.Index.description")
        }

        public static func == (lhs: IndexSet.Index, rhs: IndexSet.Index) -> Bool {
            nashiUnimplemented("IndexSet.Index.==(_:_:)")
        }

        public static func < (lhs: IndexSet.Index, rhs: IndexSet.Index) -> Bool {
            nashiUnimplemented("IndexSet.Index.<(_:_:)")
        }

        public static func <= (lhs: IndexSet.Index, rhs: IndexSet.Index) -> Bool {
            nashiUnimplemented("IndexSet.Index.<=(_:_:)")
        }

        public static func > (lhs: IndexSet.Index, rhs: IndexSet.Index) -> Bool {
            nashiUnimplemented("IndexSet.Index.>(_:_:)")
        }

        public static func >= (lhs: IndexSet.Index, rhs: IndexSet.Index) -> Bool {
            nashiUnimplemented("IndexSet.Index.>=(_:_:)")
        }
    }

    public struct RangeView: Equatable, BidirectionalCollection, Sendable {
        public typealias Index = Int

        public let startIndex: IndexSet.RangeView.Index
        public let endIndex: IndexSet.RangeView.Index

        public subscript(index: IndexSet.RangeView.Index) -> Range<IndexSet.Element> {
            nashiUnimplemented("IndexSet.RangeView.subscript(_:)")
        }

        public subscript(bounds: Range<IndexSet.RangeView.Index>) -> Slice<IndexSet.RangeView> {
            nashiUnimplemented("IndexSet.RangeView.subscript(_:)")
        }

        public func index(after i: IndexSet.RangeView.Index) -> IndexSet.RangeView.Index {
            nashiUnimplemented("IndexSet.RangeView.index(after:)")
        }

        public func index(before i: IndexSet.RangeView.Index) -> IndexSet.RangeView.Index {
            nashiUnimplemented("IndexSet.RangeView.index(before:)")
        }

        public func makeIterator() -> IndexingIterator<IndexSet.RangeView> {
            nashiUnimplemented("IndexSet.RangeView.makeIterator()")
        }

        public static func == (lhs: IndexSet.RangeView, rhs: IndexSet.RangeView) -> Bool {
            nashiUnimplemented("IndexSet.RangeView.==(_:_:)")
        }
    }

    // Creating

    public init() {
        nashiUnimplemented("IndexSet.init()")
    }

    public init(integer: IndexSet.Element) {
        nashiUnimplemented("IndexSet.init(integer:)")
    }

    public init(integersIn range: Range<IndexSet.Element>) {
        nashiUnimplemented("IndexSet.init(integersIn:)")
    }

    public init<R>(integersIn range: R) where R: RangeExpression, R.Bound == Int {
        nashiUnimplemented("IndexSet.init(integersIn:)")
    }

    @available(iOS 18.0, macOS 15.0, tvOS 18.0, watchOS 11.0, *)
    public init?(integersIn indices: RangeSet<Int>) {
        nashiUnimplemented("IndexSet.init(integersIn:)")
    }

    public init(arrayLiteral elements: Int...) {
        nashiUnimplemented("IndexSet.init(arrayLiteral:)")
    }

    public init(from decoder: any Decoder) throws {
        nashiUnimplemented("IndexSet.init(from:)")
    }

    // Counting and ends

    public var count: Int {
        nashiUnimplemented("IndexSet.count")
    }

    public var first: IndexSet.Element? {
        nashiUnimplemented("IndexSet.first")
    }

    public var last: IndexSet.Element? {
        nashiUnimplemented("IndexSet.last")
    }

    public var isEmpty: Bool {
        nashiUnimplemented("IndexSet.isEmpty")
    }

    public func count(in range: Range<IndexSet.Element>) -> Int {
        nashiUnimplemented("IndexSet.count(in:)")
    }

    public func count<R>(in range: R) -> Int where R: RangeExpression, R.Bound == Int {
        nashiUnimplemented("IndexSet.count(in:)")
    }

    // Indexes

    public var startIndex: IndexSet.Index {
        nashiUnimplemented("IndexSet.startIndex")
    }

    public var endIndex: IndexSet.Index {
        nashiUnimplemented("IndexSet.endIndex")
    }

    public subscript(index: IndexSet.Index) -> IndexSet.Element {
        nashiUnimplemented("IndexSet.subscript(_:)")
    }

    public func index(after i: IndexSet.Index) -> IndexSet.Index {
        nashiUnimplemented("IndexSet.index(after:)")
    }

    public func index(before i: IndexSet.Index) -> IndexSet.Index {
        nashiUnimplemented("IndexSet.index(before:)")
    }

    public func formIndex(after i: inout IndexSet.Index) {
        nashiUnimplemented("IndexSet.formIndex(after:)")
    }

    public func formIndex(before i: inout IndexSet.Index) {
        nashiUnimplemented("IndexSet.formIndex(before:)")
    }

    public func indexRange(in range: Range<IndexSet.Element>) -> Range<IndexSet.Index> {
        nashiUnimplemented("IndexSet.indexRange(in:)")
    }

    public func indexRange<R>(in range: R) -> Range<IndexSet.Index> where R: RangeExpression, R.Bound == Int {
        nashiUnimplemented("IndexSet.indexRange(in:)")
    }

    public func makeIterator() -> IndexingIterator<IndexSet> {
        nashiUnimplemented("IndexSet.makeIterator()")
    }

    // Set algebra

    public func union(_ other: IndexSet) -> IndexSet {
        nashiUnimplemented("IndexSet.union(_:)")
    }

    public func intersection(_ other: IndexSet) -> IndexSet {
        nashiUnimplemented("IndexSet.intersection(_:)")
    }

    public func symmetricDifference(_ other: IndexSet) -> IndexSet {
        nashiUnimplemented("IndexSet.symmetricDifference(_:)")
    }

    public mutating func formUnion(_ other: IndexSet) {
        nashiUnimplemented("IndexSet.formUnion(_:)")
    }

    public mutating func formIntersection(_ other: IndexSet) {
        nashiUnimplemented("IndexSet.formIntersection(_:)")
    }

    public mutating func formSymmetricDifference(_ other: IndexSet) {
        nashiUnimplemented("IndexSet.formSymmetricDifference(_:)")
    }

    // Inserting and removing

    @discardableResult
    public mutating func insert(_ integer: IndexSet.Element) -> (inserted: Bool, memberAfterInsert: IndexSet.Element) {
        nashiUnimplemented("IndexSet.insert(_:)")
    }

    public mutating func insert(integersIn range: Range<IndexSet.Element>) {
        nashiUnimplemented("IndexSet.insert(integersIn:)")
    }

    public mutating func insert<R>(integersIn range: R) where R: RangeExpression, R.Bound == Int {
        nashiUnimplemented("IndexSet.insert(integersIn:)")
    }

    @discardableResult
    public mutating func update(with integer: IndexSet.Element) -> IndexSet.Element? {
        nashiUnimplemented("IndexSet.update(with:)")
    }

    @discardableResult
    public mutating func remove(_ integer: IndexSet.Element) -> IndexSet.Element? {
        nashiUnimplemented("IndexSet.remove(_:)")
    }

    public mutating func remove(integersIn range: Range<IndexSet.Element>) {
        nashiUnimplemented("IndexSet.remove(integersIn:)")
    }

    public mutating func remove(integersIn range: ClosedRange<IndexSet.Element>) {
        nashiUnimplemented("IndexSet.remove(integersIn:)")
    }

    public mutating func removeAll() {
        nashiUnimplemented("IndexSet.removeAll()")
    }

    // Membership

    public func contains(_ integer: IndexSet.Element) -> Bool {
        nashiUnimplemented("IndexSet.contains(_:)")
    }

    public func contains(integersIn indexSet: IndexSet) -> Bool {
        nashiUnimplemented("IndexSet.contains(integersIn:)")
    }

    public func contains(integersIn range: Range<IndexSet.Element>) -> Bool {
        nashiUnimplemented("IndexSet.contains(integersIn:)")
    }

    public func contains<R>(integersIn range: R) -> Bool where R: RangeExpression, R.Bound == Int {
        nashiUnimplemented("IndexSet.contains(integersIn:)")
    }

    public func intersects(integersIn range: Range<IndexSet.Element>) -> Bool {
        nashiUnimplemented("IndexSet.intersects(integersIn:)")
    }

    public func intersects<R>(integersIn range: R) -> Bool where R: RangeExpression, R.Bound == Int {
        nashiUnimplemented("IndexSet.intersects(integersIn:)")
    }

    // Finding

    public func integerGreaterThan(_ integer: IndexSet.Element) -> IndexSet.Element? {
        nashiUnimplemented("IndexSet.integerGreaterThan(_:)")
    }

    public func integerGreaterThanOrEqualTo(_ integer: IndexSet.Element) -> IndexSet.Element? {
        nashiUnimplemented("IndexSet.integerGreaterThanOrEqualTo(_:)")
    }

    public func integerLessThan(_ integer: IndexSet.Element) -> IndexSet.Element? {
        nashiUnimplemented("IndexSet.integerLessThan(_:)")
    }

    public func integerLessThanOrEqualTo(_ integer: IndexSet.Element) -> IndexSet.Element? {
        nashiUnimplemented("IndexSet.integerLessThanOrEqualTo(_:)")
    }

    // Selecting

    public func filteredIndexSet(includeInteger: (IndexSet.Element) throws -> Bool) rethrows -> IndexSet {
        nashiUnimplemented("IndexSet.filteredIndexSet(includeInteger:)")
    }

    public func filteredIndexSet(in range: Range<IndexSet.Element>, includeInteger: (IndexSet.Element) throws -> Bool) rethrows -> IndexSet {
        nashiUnimplemented("IndexSet.filteredIndexSet(in:includeInteger:)")
    }

    public func filteredIndexSet(in range: ClosedRange<IndexSet.Element>, includeInteger: (IndexSet.Element) throws -> Bool) rethrows -> IndexSet {
        nashiUnimplemented("IndexSet.filteredIndexSet(in:includeInteger:)")
    }

    // Shifting

    public mutating func shift(startingAt integer: IndexSet.Element, by delta: Int) {
        nashiUnimplemented("IndexSet.shift(startingAt:by:)")
    }

    // Range view

    public var rangeView: IndexSet.RangeView {
        nashiUnimplemented("IndexSet.rangeView")
    }

    public func rangeView(of range: Range<IndexSet.Element>) -> IndexSet.RangeView {
        nashiUnimplemented("IndexSet.rangeView(of:)")
    }

    public func rangeView<R>(of range: R) -> IndexSet.RangeView where R: RangeExpression, R.Bound == Int {
        nashiUnimplemented("IndexSet.rangeView(of:)")
    }

    // Requirements of the conformances

    public var description: String {
        nashiUnimplemented("IndexSet.description")
    }

    public var debugDescription: String {
        nashiUnimplemented("IndexSet.debugDescription")
    }

    public var customMirror: Mirror {
        nashiUnimplemented("IndexSet.customMirror")
    }

    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("IndexSet.hash(into:)")
    }

    public static func == (lhs: IndexSet, rhs: IndexSet) -> Bool {
        nashiUnimplemented("IndexSet.==(_:_:)")
    }

    public func encode(to encoder: any Encoder) throws {
        nashiUnimplemented("IndexSet.encode(to:)")
    }
}
