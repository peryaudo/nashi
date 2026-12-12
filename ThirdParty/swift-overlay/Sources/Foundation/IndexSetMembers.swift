// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 2014 - 2017 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See https://swift.org/LICENSE.txt for license information
// See https://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// Of IndexSet, the positions (IndexSet.Index and the members that make one and move it), the union,
// the coding with its private keys and the conversions from and to NSIndexSet; of NSIndexSet, the
// iterator and the AnyHashable form.
// Adapted from swiftlang/swift, tag swift-5.4-RELEASE: these members of IndexSet and NSIndexSet in
// `stdlib/public/Darwin/Foundation/IndexSet.swift`, and NSIndexSetIterator with `makeIterator()` in
// `stdlib/public/Darwin/Foundation/NSIndexSet.swift`. Changed by Nashi: the ranges are read from the
// set's list and not from the class; a position at either end of the set still moves by one; and an
// IndexSet holds an immutable NSIndexSet, which is the object it bridges to (B2, B4, B9 of
// docs/spec/Foundation/NSIndexSet.md), where upstream holds a pair of handles; from Objective-C it
// keeps a copy, which a mutable set makes as a new immutable one (B5). The rest of IndexSet is in
// Sources/Foundation/ValueTypes/IndexSet.swift. What the members answer is in
// docs/spec/Foundation/IndexSet.md, called the memo here, and docs/spec/Foundation/NSIndexSet.md
// (D29, D30, B1 to B11).

import ObjectiveC

extension IndexSet {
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

    /// The set of more ranges is copied and each range of the other is inserted into it, the
    /// other set taking the part of the copy when the two have as many ranges (memo, "Negative
    /// locations and lengths").
    public func union(_ other: IndexSet) -> IndexSet {
        let sparse = ranges.count > other.ranges.count
        var result = sparse ? self : other
        let dense = sparse ? other : self
        for r in dense.ranges {
            result.insert(integersIn: r)
        }
        return result
    }

    public mutating func formUnion(_ other: IndexSet) {
        self = union(other)
    }
}

extension IndexSet: Codable {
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

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        var list = container.nestedUnkeyedContainer(forKey: .indexes)
        for r in ranges {
            var item = list.nestedContainer(keyedBy: RangeCodingKeys.self)
            try item.encode(r.lowerBound, forKey: .location)
            try item.encode(r.count, forKey: .length)
        }
    }
}

extension IndexSet: ReferenceConvertible {
    public typealias ReferenceType = NSIndexSet
}

extension IndexSet: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSIndexSet

    public func _bridgeToObjectiveC() -> NSIndexSet {
        storage
    }

    public static func _forceBridgeFromObjectiveC(_ x: NSIndexSet, result: inout IndexSet?) {
        result = IndexSet(storage: x.copy() as! NSIndexSet)
    }

    /// Every NSIndexSet is an IndexSet, so the conversion never fails.
    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ x: NSIndexSet, result: inout IndexSet?) -> Bool {
        result = IndexSet(storage: x.copy() as! NSIndexSet)
        return true
    }

    /// `source` is nil only where Objective-C returned nil against its declaration; the empty
    /// set is the value for it.
    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSIndexSet?) -> IndexSet {
        guard let source else {
            return IndexSet()
        }
        return IndexSet(storage: source.copy() as! NSIndexSet)
    }
}

extension NSIndexSet: _HasCustomAnyHashableRepresentation {
    /// B7: an index set is one key with the IndexSet it bridges to.
    @nonobjc
    public func _toCustomAnyHashable() -> AnyHashable? {
        AnyHashable(IndexSet._unconditionallyBridgeFromObjectiveC(self))
    }
}

extension NSIndexSet: Sequence {
    public func makeIterator() -> NSIndexSetIterator {
        NSIndexSetIterator(self)
    }
}

/// D23, I2, I3 of docs/spec/Foundation/NSIndexSet.md: reads the set at each call, from `firstIndex`
/// on by `indexGreaterThanIndex(_:)`; once it has answered nil it answers nil again.
public struct NSIndexSetIterator: IteratorProtocol {
    public typealias Element = Int

    private let set: NSIndexSet
    private var last: Int?
    private var finished = false

    internal init(_ set: NSIndexSet) {
        self.set = set
    }

    public mutating func next() -> Int? {
        if finished { return nil }
        let value = last.map { set.indexGreaterThanIndex($0) } ?? set.firstIndex
        if value == NSNotFound {
            finished = true
            return nil
        }
        last = value
        return value
    }
}
