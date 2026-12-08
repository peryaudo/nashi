// SPDX-License-Identifier: Apache-2.0
// The members of NSArray and NSMutableArray that Swift alone has or that take Swift's types
// (docs/spec/Foundation/NSArray.md): the array literal and the variadic initializer, the
// initializer from an NSArray, the class as a Sequence, the mirror, the members that take a
// block, an IndexSet, a Comparator or Data, the binary search, the path filter and the joined
// text, and the type alias Comparator. The rest of the two classes is NSArray.m. Writing to and
// reading from a property list waits for Foundation/PropertyList, and `init(coder:)` and
// `encode(with:)` wait for NSCoder, which the target does not declare yet.
//
// The options `.concurrent` of NSEnumerationOptions and NSSortOptions are hints that may be
// ignored ([EO], [SO] of the memo), and are: every block runs on the caller's thread, in order.
// Sorting is always stable, which `.stable` asks for and nothing forbids without it (D43).

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

/// https://developer.apple.com/documentation/foundation/comparator (D42).
public typealias Comparator = (Any, Any) -> ComparisonResult

extension NSArray: ExpressibleByArrayLiteral {
    /// D6: the listed elements, in their order.
    public required convenience init(arrayLiteral elements: Any...) {
        self.init(array: elements)
    }
}

extension NSArray {
    /// D12.
    public convenience init(objects elements: Any...) {
        self.init(array: elements)
    }

    /// D10: the objects of the other array as they are, without a conversion through Array.
    @nonobjc
    public convenience init(array anArray: NSArray) {
        self.init(array: (0..<anArray.count).map { anArray.object(at: $0) })
    }

    /// D9, the form whose pointer is not optional.
    public convenience init(objects: UnsafePointer<AnyObject>, count cnt: Int) {
        self.init(objects: Optional(objects), count: cnt)
    }
}

extension NSArray: Sequence {
    /// D36: the elements through fast enumeration.
    public final func makeIterator() -> NSFastEnumerationIterator {
        NSFastEnumerationIterator(self)
    }

    @nonobjc
    public var underestimatedCount: Int {
        count
    }
}

extension NSArray: CustomReflectable {
    /// The mirror of the elements as an array of objects, a child per element with no label
    /// (T10).
    public var customMirror: Mirror {
        Mirror(reflecting: self as [AnyObject])
    }
}

extension NSArray: NSSecureCoding {}

extension NSArray: _HasCustomAnyHashableRepresentation {
    /// The Array of the elements as AnyHashable, as NSString is its String
    /// (stdlib/public/Darwin/Foundation/NSArray.swift of swiftlang/swift, release 5.4); an array
    /// put in a Swift Set or used as a key comes back as an NSArray of the bridged elements
    /// (C7 of docs/spec/Foundation/NSSet.md).
    @nonobjc
    public func _toCustomAnyHashable() -> AnyHashable? {
        AnyHashable(self as! [AnyHashable])
    }
}

// MARK: - Reading by an index set

extension NSArray {
    /// Whether every index of the set lies in the array.
    fileprivate func holds(_ indexes: IndexSet) -> Bool {
        guard let first = indexes.first, let last = indexes.last else {
            return true
        }
        return first >= 0 && last < count
    }

    /// D18.
    public func objects(at indexes: IndexSet) -> [Any] {
        guard holds(indexes) else {
            nashiUnimplemented("NSArray.objects(at:)")
        }
        return indexes.map { object(at: $0) }
    }
}

// MARK: - Blocks

extension NSArray {
    /// Hands each index of the set to `body` with the stop flag of D24, from the lowest up or,
    /// with `.reverse`, from the highest down, until `body` sets the flag. Every index of the set
    /// must lie in the array (I11).
    private func walk(_ indexes: IndexSet, _ options: NSEnumerationOptions, _ api: String, _ body: (Int, UnsafeMutablePointer<ObjCBool>) -> Void) {
        guard holds(indexes) else {
            nashiUnimplemented(api)
        }
        let order = options.contains(.reverse) ? Array(indexes.reversed()) : Array(indexes)
        var stop = ObjCBool(false)
        withUnsafeMutablePointer(to: &stop) { flag in
            for index in order {
                body(index, flag)
                if flag.pointee.boolValue {
                    return
                }
            }
        }
    }

    private var everyIndex: IndexSet {
        IndexSet(integersIn: 0..<count)
    }

    /// D32 to D34.
    public func enumerateObjects(_ block: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Void) {
        enumerateObjects(at: everyIndex, options: [], using: block)
    }

    public func enumerateObjects(options opts: NSEnumerationOptions = [], using block: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Void) {
        enumerateObjects(at: everyIndex, options: opts, using: block)
    }

    public func enumerateObjects(at s: IndexSet, options opts: NSEnumerationOptions = [], using block: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Void) {
        walk(s, opts, "NSArray.enumerateObjects(at:options:using:)") { index, stop in
            block(object(at: index), index, stop)
        }
    }

    /// D25 to D27: the first index, in the order of the walk, whose element passes.
    public func indexOfObject(passingTest predicate: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Int {
        indexOfObject(at: everyIndex, options: [], passingTest: predicate)
    }

    public func indexOfObject(options opts: NSEnumerationOptions = [], passingTest predicate: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Int {
        indexOfObject(at: everyIndex, options: opts, passingTest: predicate)
    }

    public func indexOfObject(at s: IndexSet, options opts: NSEnumerationOptions = [], passingTest predicate: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Int {
        var found = NSNotFound
        walk(s, opts, "NSArray.indexOfObject(at:options:passingTest:)") { index, stop in
            if predicate(object(at: index), index, stop) {
                found = index
                stop.pointee = true
            }
        }
        return found
    }

    /// D28.
    public func indexesOfObjects(passingTest predicate: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> IndexSet {
        indexesOfObjects(at: everyIndex, options: [], passingTest: predicate)
    }

    public func indexesOfObjects(options opts: NSEnumerationOptions = [], passingTest predicate: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> IndexSet {
        indexesOfObjects(at: everyIndex, options: opts, passingTest: predicate)
    }

    public func indexesOfObjects(at s: IndexSet, options opts: NSEnumerationOptions = [], passingTest predicate: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> IndexSet {
        var passing = IndexSet()
        walk(s, opts, "NSArray.indexesOfObjects(at:options:passingTest:)") { index, stop in
            if predicate(object(at: index), index, stop) {
                passing.insert(index)
            }
        }
        return passing
    }
}

// MARK: - The binary search

extension NSArray {
    /// D29, D30: the comparator gets an element first and the object second (I15). The search
    /// narrows a range of n > 1 candidates by probing its start plus the greatest power of two
    /// below n, then compares the one candidate left; the sweeps of N14 record this order.
    /// Without `.firstEqual` and `.lastEqual` it answers the first equal element it meets; an
    /// equal element sends `.firstEqual` left and `.lastEqual` right.
    public func index(of obj: Any, inSortedRange r: NSRange, options opts: NSBinarySearchingOptions = [], usingComparator cmp: (Any, Any) -> ComparisonResult) -> Int {
        guard r.location >= 0, r.length >= 0, r.location <= count, r.length <= count - r.location,
              !(opts.contains(.firstEqual) && opts.contains(.lastEqual)) else {
            nashiUnimplemented("NSArray.index(of:inSortedRange:options:usingComparator:)")
        }
        let insertion = opts.contains(.insertionIndex)
        let first = opts.contains(.firstEqual), last = opts.contains(.lastEqual)
        func order(_ index: Int) -> ComparisonResult {
            cmp(object(at: index), obj)
        }
        var low = r.location, size = r.length
        guard size > 0 else {
            return insertion ? low : NSNotFound
        }
        // Whether the element just after the candidates compared equal.
        var equalAfter = false
        while size > 1 {
            let probe = low + (1 << (Int.bitWidth - 1 - (size - 1).leadingZeroBitCount))
            let result = order(probe)
            if result == .orderedSame && !first && !last {
                return probe
            }
            if result == .orderedAscending || (result == .orderedSame && last) {
                size -= probe - low
                low = probe
            } else {
                size = probe - low
                equalAfter = result == .orderedSame
            }
        }
        let result = order(low)
        if result == .orderedSame {
            return last && insertion ? low + 1 : low
        }
        if result == .orderedAscending {
            return (first && equalAfter) || insertion ? low + 1 : NSNotFound
        }
        return insertion ? low : NSNotFound
    }
}

// MARK: - Sorting

/// A stable merge sort: an element goes before one that precedes it only when `descending`
/// answers true for the two in their order.
private func merged(_ elements: [Any], _ descending: (Any, Any) -> Bool) -> [Any] {
    var from = elements, to = elements
    var width = 1
    while width < from.count {
        var start = 0
        while start < from.count {
            let middle = min(start + width, from.count), end = min(middle + width, from.count)
            var left = start, right = middle, out = start
            while left < middle && right < end {
                if descending(from[left], from[right]) {
                    to[out] = from[right]
                    right += 1
                } else {
                    to[out] = from[left]
                    left += 1
                }
                out += 1
            }
            while left < middle {
                to[out] = from[left]
                left += 1
                out += 1
            }
            while right < end {
                to[out] = from[right]
                right += 1
                out += 1
            }
            start += 2 * width
        }
        swap(&from, &to)
        width *= 2
    }
    return from
}

extension NSArray {
    fileprivate var elements: [Any] {
        (0..<count).map { object(at: $0) }
    }

    /// D45: one hash per element in the array's order, each the low four bytes of the element's
    /// hash, least significant first (S8).
    public var sortedArrayHint: Data {
        var bytes: [UInt8] = []
        for index in 0..<count {
            withUnsafeBytes(of: UInt32(truncatingIfNeeded: (object(at: index) as AnyObject).hash).littleEndian) { bytes.append(contentsOf: $0) }
        }
        return Data(bytes)
    }

    /// D44: the function's answer, an Int, orders two elements by its sign.
    public func sortedArray(_ comparator: (Any, Any, UnsafeMutableRawPointer?) -> Int, context: UnsafeMutableRawPointer?) -> [Any] {
        merged(elements) { comparator($0, $1, context) > 0 }
    }

    /// D45: the hint can only make sorting faster, so the result is that of D44 whatever it holds.
    public func sortedArray(_ comparator: (Any, Any, UnsafeMutableRawPointer?) -> Int, context: UnsafeMutableRawPointer?, hint: Data?) -> [Any] {
        sortedArray(comparator, context: context)
    }

    /// D43.
    public func sortedArray(comparator cmptr: (Any, Any) -> ComparisonResult) -> [Any] {
        sortedArray(options: [], usingComparator: cmptr)
    }

    public func sortedArray(options opts: NSSortOptions = [], usingComparator cmptr: (Any, Any) -> ComparisonResult) -> [Any] {
        merged(elements) { cmptr($0, $1) == .orderedDescending }
    }
}

extension NSMutableArray {
    /// D47: the receiver itself takes the order the class's sorting gives.
    public func sort(_ compare: (Any, Any, UnsafeMutableRawPointer?) -> Int, context: UnsafeMutableRawPointer?) {
        setArray(sortedArray(compare, context: context))
    }

    public func sort(comparator cmptr: (Any, Any) -> ComparisonResult) {
        setArray(sortedArray(comparator: cmptr))
    }

    public func sort(options opts: NSSortOptions = [], usingComparator cmptr: (Any, Any) -> ComparisonResult) {
        setArray(sortedArray(options: opts, usingComparator: cmptr))
    }
}

// MARK: - Text and paths

extension NSArray {
    /// D48: a string as it is, any other element by its description.
    public func componentsJoined(by separator: String) -> String {
        elements.map { element in
            (element as? String) ?? String(describing: element as AnyObject)
        }.joined(separator: separator)
    }

    /// D51: the elements whose extension, by the rules of `pathExtension`, is one of the given
    /// ones, compared as strings; a path without an extension matches none (T11). Every element
    /// must be a string (T12).
    public func pathsMatchingExtensions(_ filterTypes: [String]) -> [String] {
        elements.compactMap { element in
            guard let path = element as? String else {
                nashiUnimplemented("NSArray.pathsMatchingExtensions(_:)")
            }
            let found = pathExtension(of: path)
            return !found.isEmpty && filterTypes.contains(found) ? path : nil
        }
    }
}

// MARK: - Changing by an index set

extension NSMutableArray {
    /// D56: each object at its index, in ascending order of index, each after the ones before;
    /// the counts must agree (M5).
    public func insert(_ objects: [Any], at indexes: IndexSet) {
        guard objects.count == indexes.count else {
            nashiUnimplemented("NSMutableArray.insert(_:at:)")
        }
        for (object, index) in zip(objects, indexes) {
            insert(object, at: index)
        }
    }

    /// D60: the indexes are places in the array as it is when the call is made, and must lie in
    /// it (M11).
    public func removeObjects(at indexes: IndexSet) {
        guard holds(indexes) else {
            nashiUnimplemented("NSMutableArray.removeObjects(at:)")
        }
        for index in indexes.reversed() {
            removeObject(at: index)
        }
    }

    /// D65: index and object paired in their orders; the counts must agree (M19).
    public func replaceObjects(at indexes: IndexSet, with objects: [Any]) {
        guard objects.count == indexes.count, holds(indexes) else {
            nashiUnimplemented("NSMutableArray.replaceObjects(at:with:)")
        }
        for (index, object) in zip(indexes, objects) {
            replaceObject(at: index, with: object)
        }
    }
}

// MARK: - Property lists

extension NSArray {
    public func write(to url: URL) throws {
        nashiUnimplemented("NSArray.write(to:)")
    }

    public func write(to url: URL, atomically: Bool) -> Bool {
        nashiUnimplemented("NSArray.write(to:atomically:)")
    }

    public func write(toFile path: String, atomically useAuxiliaryFile: Bool) -> Bool {
        nashiUnimplemented("NSArray.write(toFile:atomically:)")
    }

    public convenience init?(contentsOf url: URL) {
        nashiUnimplemented("NSArray.init(contentsOf:)")
    }

    public convenience init(contentsOf url: URL, error: ()) throws {
        nashiUnimplemented("NSArray.init(contentsOf:error:)")
    }

    public convenience init?(contentsOfFile path: String) {
        nashiUnimplemented("NSArray.init(contentsOfFile:)")
    }
}
