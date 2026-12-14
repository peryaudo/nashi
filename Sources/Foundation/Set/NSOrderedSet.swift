// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nsorderedset and
// https://developer.apple.com/documentation/foundation/nsmutableorderedset.
// D, C, Q, etc. refer to the rules and oracle answers in docs/spec/Foundation/NSOrderedSet.md.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

private func span(_ range: NSRange, within count: Int) -> Range<Int> {
    precondition(range.location >= 0 && range.location <= count)
    precondition(range.length >= 0 && range.length <= count - range.location)
    return range.location..<(range.location + range.length)
}

private func buffer(_ objects: UnsafePointer<AnyObject>?, _ count: Int) -> UnsafeBufferPointer<AnyObject> {
    precondition(count >= 0 && (count == 0 || objects != nil))
    return UnsafeBufferPointer(start: objects, count: count)
}

// D2, Q6. Keep the insertion hash even when a member changes. Equality still sees
// the current object. Reordering can then rebuild the index without messaging members.
private struct Member {
    let object: AnyObject
    let hash: Int

    init(_ value: Any) {
        object = value as AnyObject
        hash = object.hash
    }
}

private func equalObjects(_ lhs: AnyObject, _ rhs: AnyObject) -> Bool {
    lhs === rhs || lhs.isEqual(rhs)
}

private struct OrderedMembers {
    private(set) var order: [Member] = []
    private var positions: [Int: [Int]] = [:]

    init(capacity: Int = 0) {
        precondition(capacity >= 0)
        order.reserveCapacity(capacity)
        positions.reserveCapacity(capacity)
    }

    init(unique members: [Member]) {
        order = members
        for (index, member) in members.enumerated() {
            positions[member.hash, default: []].append(index)
        }
    }

    func index(of member: Member) -> Int? {
        positions[member.hash]?.first { equalObjects(order[$0].object, member.object) }
    }

    mutating func insertUnique(_ member: Member, at index: Int) {
        if index == order.count {
            positions[member.hash, default: []].append(index)
            order.append(member)
        } else {
            order.insert(member, at: index)
            self = OrderedMembers(unique: order)
        }
    }
}

@objc(NSOrderedSet)
open class NSOrderedSet: NSObject, NSCopying, NSMutableCopying, NSSecureCoding, NSFastEnumeration,
                          ExpressibleByArrayLiteral, Sequence {
    fileprivate var members = OrderedMembers()

    public override init() {
        super.init()
    }

    fileprivate convenience init(members: OrderedMembers) {
        self.init()
        if let mutable = self as? NSMutableOrderedSet, type(of: self) != NSMutableOrderedSet.self {
            for member in members.order { mutable.add(member.object) }
        } else {
            self.members = members
        }
    }

    public init(objects: UnsafePointer<AnyObject>?, count cnt: Int) {
        super.init()
        for object in buffer(objects, cnt) {
            insertIfAbsent(object, at: count)
        }
    }

    public convenience init(objects: UnsafePointer<AnyObject>, count cnt: Int) {
        self.init(objects: Optional(objects), count: cnt)
    }

    public convenience init(object: Any) {
        self.init(array: [object])
    }

    public convenience init(array: [Any]) {
        self.init(array: array, copyItems: false)
    }

    public convenience init(array: [Any], copyItems flag: Bool) {
        self.init(array: array, range: NSRange(location: 0, length: array.count), copyItems: flag)
    }

    // C2 to C4. Copy every selected occurrence before checking for duplicates.
    public convenience init(array: [Any], range: NSRange, copyItems flag: Bool) {
        let objects: [AnyObject] = array[span(range, within: array.count)].map { value in
            let object = value as AnyObject
            return flag ? (object as! NSCopying).copy(with: nil) as AnyObject : object
        }
        self.init(objects: objects, count: objects.count)
    }

    public convenience init(orderedSet set: NSOrderedSet) {
        self.init(members: set.memberSnapshot)
    }

    public convenience init(orderedSet set: NSOrderedSet, copyItems flag: Bool) {
        self.init(array: set.array, copyItems: flag)
    }

    public convenience init(orderedSet set: NSOrderedSet, range: NSRange, copyItems flag: Bool) {
        self.init(array: set.array, range: range, copyItems: flag)
    }

    public convenience init(set: Set<AnyHashable>) {
        self.init(set: set, copyItems: false)
    }

    public convenience init(set: Set<AnyHashable>, copyItems flag: Bool) {
        self.init(array: set.map { $0.base }, copyItems: flag)
    }

    public convenience init(objects elements: Any...) {
        self.init(array: elements)
    }

    public required convenience init(arrayLiteral elements: Any...) {
        self.init(array: elements)
    }

    // docs/spec/Foundation/NSOrderedSet.md Y13: both ordered-set classes support secure coding.
    open class var supportsSecureCoding: Bool { true }

    public required init?(coder: NSCoder) {
        super.init()
        var decoded = OrderedMembers()
        // Y8, Y15. Numbered fields are scanned independently of member uniqueness.
        var index = 0
        while true {
            let key = "NS.object.\(index)"
            guard coder.containsValue(forKey: key) else { break }
            guard let object = decodeMember(coder, forKey: key), coder.error == nil else { return nil }
            let member = Member(object)
            if decoded.index(of: member) == nil {
                decoded.insertUnique(member, at: decoded.order.count)
            }
            index += 1
        }
        guard coder.error == nil else { return nil }
        members = decoded
    }

    open func encode(with coder: NSCoder) {
        precondition(coder.allowsKeyedCoding, "Ordered-set encoding requires a keyed coder")
        for (index, object) in array.enumerated() {
            coder.encode(object, forKey: "NS.object.\(index)")
        }
    }

    fileprivate func insertIfAbsent(_ object: Any, at index: Int) {
        precondition(index >= 0 && index <= count)
        let member = Member(object)
        if members.index(of: member) == nil {
            members.insertUnique(member, at: index)
        }
    }

    // MARK: - Queries and copies

    @objc open var count: Int { members.order.count }
    @objc open var firstObject: Any? { count == 0 ? nil : object(at: 0) }
    @objc open var lastObject: Any? {
        let end = count
        return end == 0 ? nil : object(at: end - 1)
    }

    @objc(objectAtIndex:)
    open func object(at idx: Int) -> Any { members.order[idx].object }

    open subscript(idx: Int) -> Any { object(at: idx) }

    open func objects(at indexes: IndexSet) -> [Any] {
        indexes.map { object(at: $0) }
    }

    @objc(indexOfObject:)
    open func index(of object: Any) -> Int {
        members.index(of: Member(object)) ?? NSNotFound
    }

    @objc(containsObject:)
    open func contains(_ object: Any) -> Bool { index(of: object) != NSNotFound }

    open var array: [Any] { (0..<count).map { object(at: $0) } }
    open var set: Set<AnyHashable> { Set(array.map { $0 as! AnyHashable }) }

    // K10. Subclasses may provide their own storage through count and object(at:).
    fileprivate var memberSnapshot: OrderedMembers {
        if type(of: self) == NSOrderedSet.self || type(of: self) == NSMutableOrderedSet.self {
            return members
        }
        return OrderedMembers(unique: array.map(Member.init))
    }

    open var reversed: NSOrderedSet {
        NSOrderedSet(members: OrderedMembers(unique: memberSnapshot.order.reversed()))
    }

    open func copy(with zone: NSZone? = nil) -> Any { self }

    open func mutableCopy(with zone: NSZone? = nil) -> Any {
        NSMutableOrderedSet(members: memberSnapshot)
    }

    // V1 to V6. Order matters to equality. Equal counts can share a hash.
    open override var hash: Int { count }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSOrderedSet else { return false }
        return isEqual(to: other)
    }

    @objc(isEqualToOrderedSet:)
    open func isEqual(to other: NSOrderedSet) -> Bool {
        let size = count
        guard size == other.count else { return false }
        return (0..<size).allSatisfy {
            equalObjects(object(at: $0) as AnyObject, other.object(at: $0) as AnyObject)
        }
    }

    open func intersects(_ other: NSOrderedSet) -> Bool {
        (0..<count).contains { other.contains(object(at: $0)) }
    }

    open func intersectsSet(_ set: Set<AnyHashable>) -> Bool {
        set.contains { contains($0.base) }
    }

    open func isSubset(of other: NSOrderedSet) -> Bool {
        (0..<count).allSatisfy { other.contains(object(at: $0)) }
    }

    open func isSubset(of set: Set<AnyHashable>) -> Bool {
        isSubset(of: NSOrderedSet(set: set))
    }

    // MARK: - Enumeration

    private var snapshot: NSArray { array as NSArray }

    @objc open func objectEnumerator() -> NSEnumerator { snapshot.objectEnumerator() }
    @objc open func reverseObjectEnumerator() -> NSEnumerator { snapshot.reverseObjectEnumerator() }

    public var underestimatedCount: Int { count }

    // E6. A mutable receiver shares its storage with an immutable copy until the next edit.
    public func makeIterator() -> NSFastEnumerationIterator {
        NSFastEnumerationIterator(copy(with: nil) as! NSOrderedSet)
    }

    public func countByEnumerating(with state: UnsafeMutablePointer<NSFastEnumerationState>,
                                   objects: AutoreleasingUnsafeMutablePointer<AnyObject?>, count length: Int) -> Int {
        orderedBatch(self, state, objects, length)
    }

    open func enumerateObjects(_ block: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Void) {
        enumerateObjects(options: [], using: block)
    }

    // E6. Forward callbacks see live members. After growth the final callback
    // keeps its index but receives the first member.
    open func enumerateObjects(options opts: NSEnumerationOptions = [], using block: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Void) {
        let initialCount = count
        var stop = ObjCBool(false)
        if opts.contains(.reverse) {
            for index in (0..<initialCount).reversed() where index < count {
                block(object(at: index), index, &stop)
                if stop.boolValue { return }
            }
            return
        }
        var index = 0
        while !stop.boolValue {
            let end = count
            guard index < end else { return }
            let wraps = end > initialCount && index == end - 1
            block(object(at: wraps ? 0 : index), index, &stop)
            index += 1
        }
    }

    open func enumerateObjects(at s: IndexSet, options opts: NSEnumerationOptions = [], using block: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Void) {
        snapshot.enumerateObjects(at: s, options: opts, using: block)
    }

    // MARK: - Searches and sorting (D16 to D20, D27)

    open func index(of object: Any, inSortedRange range: NSRange, options opts: NSBinarySearchingOptions = [], usingComparator cmp: Comparator) -> Int {
        snapshot.index(of: object, inSortedRange: range, options: opts, usingComparator: cmp)
    }

    open func index(ofObjectPassingTest predicate: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Int {
        index([], ofObjectPassingTest: predicate)
    }

    open func index(_ opts: NSEnumerationOptions = [], ofObjectPassingTest predicate: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Int {
        snapshot.indexOfObject(options: opts, passingTest: predicate)
    }

    open func index(ofObjectAt s: IndexSet, options opts: NSEnumerationOptions = [], passingTest predicate: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Int {
        snapshot.indexOfObject(at: s, options: opts, passingTest: predicate)
    }

    open func indexes(ofObjectsPassingTest predicate: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> IndexSet {
        indexes(options: [], ofObjectsPassingTest: predicate)
    }

    open func indexes(options opts: NSEnumerationOptions = [], ofObjectsPassingTest predicate: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> IndexSet {
        snapshot.indexesOfObjects(options: opts, passingTest: predicate)
    }

    open func indexes(ofObjectsAt s: IndexSet, options opts: NSEnumerationOptions = [], passingTest predicate: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> IndexSet {
        snapshot.indexesOfObjects(at: s, options: opts, passingTest: predicate)
    }

    open func sortedArray(comparator cmptr: Comparator) -> [Any] {
        sortedArray(options: [], usingComparator: cmptr)
    }

    open func sortedArray(options opts: NSSortOptions = [], usingComparator cmptr: Comparator) -> [Any] {
        snapshot.sortedArray(options: opts, usingComparator: cmptr)
    }

    @objc(descriptionWithLocale:)
    open func description(withLocale locale: Any?) -> String {
        description(withLocale: locale, indent: 0)
    }

    @objc(descriptionWithLocale:indent:)
    open func description(withLocale locale: Any?, indent level: Int) -> String {
        orderedDescription(snapshot, locale as AnyObject?, level) as String
    }
}

@_silgen_name("_NashiOrderedSetBatch")
private func orderedBatch(_ set: NSOrderedSet, _ state: UnsafeMutablePointer<NSFastEnumerationState>,
                          _ objects: AutoreleasingUnsafeMutablePointer<AnyObject?>, _ length: Int) -> Int

@_silgen_name("_NashiOrderedSetDescription")
private func orderedDescription(_ members: NSArray, _ locale: AnyObject?, _ level: Int) -> NSString

@objc(NSMutableOrderedSet)
open class NSMutableOrderedSet: NSOrderedSet {
    // docs/spec/Foundation/NSCoding.md, Y15. This archive class opts in to secure decoding.
    open override class var supportsSecureCoding: Bool { true }

    // D4. Subclasses can delegate directly to either empty initializer.
    public override init() {
        super.init()
    }

    public init(capacity numItems: Int) {
        super.init()
        members = OrderedMembers(capacity: numItems)
    }

    public override convenience init(objects: UnsafePointer<AnyObject>?, count cnt: Int) {
        self.init(capacity: cnt)
        add(objects, count: cnt)
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    open override func copy(with zone: NSZone? = nil) -> Any {
        NSOrderedSet(members: memberSnapshot)
    }

    // MARK: - Insertion and removal (D32 to D34)

    @objc(addObject:)
    open func add(_ object: Any) {
        insert(object, at: count)
    }

    open func add(_ objects: UnsafePointer<AnyObject>?, count: Int) {
        for object in buffer(objects, count) { add(object) }
    }

    open func addObjects(from array: [Any]) {
        for object in array { add(object) }
    }

    @objc(insertObject:atIndex:)
    open func insert(_ object: Any, at idx: Int) {
        insertIfAbsent(object, at: idx)
    }

    open func insert(_ objects: [Any], at indexes: IndexSet) {
        precondition(objects.count == indexes.count)
        for (object, index) in zip(objects, indexes) {
            insert(object, at: index)
        }
    }

    @objc(removeObject:)
    open func remove(_ object: Any) {
        let index = index(of: object)
        if index != NSNotFound { removeObject(at: index) }
    }

    @objc(removeObjectAtIndex:)
    open func removeObject(at idx: Int) {
        var order = members.order
        order.remove(at: idx)
        members = OrderedMembers(unique: order)
    }

    // Batch edits can reuse insertion hashes only when we own the storage.
    // Subclasses supply their own primitives (D1, K10).
    private func removeSelected(_ indexes: IndexSet) {
        guard let first = indexes.first, let last = indexes.last else { return }
        precondition(first >= 0 && last < count)
        if type(of: self) == NSMutableOrderedSet.self {
            let kept = members.order.enumerated().compactMap { indexes.contains($0.offset) ? nil : $0.element }
            members = OrderedMembers(unique: kept)
        } else {
            for index in indexes.reversed() { removeObject(at: index) }
        }
    }

    open func removeObjects(at indexes: IndexSet) {
        removeSelected(indexes)
    }

    open func removeObjects(in array: [Any]) {
        removeSelected(IndexSet(array.map { index(of: $0) }.filter { $0 != NSNotFound }))
    }

    open func removeObjects(in range: NSRange) {
        removeSelected(IndexSet(integersIn: span(range, within: count)))
    }

    @objc open func removeAllObjects() {
        removeSelected(IndexSet(integersIn: 0..<count))
    }

    // MARK: - Replacing and reordering (D35 to D37)

    // M11. An equal object replaces the member at this index, but a member
    // elsewhere prevents the replacement entirely.
    @objc(replaceObjectAtIndex:withObject:)
    open func replaceObject(at idx: Int, with object: Any) {
        precondition(members.order.indices.contains(idx))
        let replacement = Member(object)
        if let existing = members.index(of: replacement), existing != idx { return }
        var order = members.order
        order[idx] = replacement
        members = OrderedMembers(unique: order)
    }

    // M12. Keep the supplied insertion indexes even when a duplicate is skipped.
    open func replaceObjects(at indexes: IndexSet, with objects: [Any]) {
        precondition(indexes.count == objects.count)
        removeObjects(at: indexes)
        insert(objects, at: indexes)
    }

    // M13. A range advances only by the number of actual insertions.
    open func replaceObjects(in range: NSRange, with objects: UnsafePointer<AnyObject>?, count: Int) {
        let replacements = buffer(objects, count)
        removeObjects(in: range)
        let remaining = self.count
        for object in replacements {
            insert(object, at: range.location + (self.count - remaining))
        }
    }

    open func setObject(_ obj: Any, at idx: Int) {
        if idx == count {
            add(obj)
        } else {
            replaceObject(at: idx, with: obj)
        }
    }

    open override subscript(idx: Int) -> Any {
        get { object(at: idx) }
        set { setObject(newValue, at: idx) }
    }

    // Read the entire selection before removing it so uniqueness never blocks a swap.
    private func reorder(_ indexes: IndexSet, from sources: [Int], to start: Int? = nil) {
        if type(of: self) == NSMutableOrderedSet.self {
            let moving = sources.map { members.order[$0] }
            var order = members.order
            if let start {
                order = order.enumerated().compactMap { indexes.contains($0.offset) ? nil : $0.element }
                order.insert(contentsOf: moving, at: start)
            } else {
                for (index, member) in zip(indexes, moving) { order[index] = member }
            }
            members = OrderedMembers(unique: order)
        } else {
            let moving = sources.map { object(at: $0) }
            removeSelected(indexes)
            let targets = start.map { IndexSet(integersIn: $0..<($0 + moving.count)) } ?? indexes
            insert(moving, at: targets)
        }
    }

    open func moveObjects(at indexes: IndexSet, to idx: Int) {
        precondition(idx >= 0 && idx <= count - indexes.count)
        reorder(indexes, from: Array(indexes), to: idx)
    }

    open func exchangeObject(at idx1: Int, withObjectAt idx2: Int) {
        let indexes: IndexSet = [idx1, idx2]
        reorder(indexes, from: indexes.reversed())
    }

    open func sort(comparator cmptr: Comparator) {
        sort(options: [], usingComparator: cmptr)
    }

    open func sort(options opts: NSSortOptions = [], usingComparator cmptr: Comparator) {
        sortRange(NSRange(location: 0, length: count), options: opts, usingComparator: cmptr)
    }

    open func sortRange(_ range: NSRange, options opts: NSSortOptions = [], usingComparator cmptr: Comparator) {
        let bounds = span(range, within: count)
        let objects = bounds.map { object(at: $0) }
        let sources = bounds.sorted {
            cmptr(objects[$0 - bounds.lowerBound], objects[$1 - bounds.lowerBound]) == .orderedAscending
        }
        reorder(IndexSet(integersIn: bounds), from: sources)
    }

    // MARK: - Set operations (D38, W1 to W4)

    open func intersect(_ other: NSOrderedSet) {
        removeSelected(IndexSet((0..<count).filter { !other.contains(object(at: $0)) }))
    }

    open func intersectSet(_ other: Set<AnyHashable>) {
        intersect(NSOrderedSet(set: other))
    }

    open func minus(_ other: NSOrderedSet) {
        removeSelected(IndexSet((0..<count).filter { other.contains(object(at: $0)) }))
    }

    open func minusSet(_ other: Set<AnyHashable>) {
        minus(NSOrderedSet(set: other))
    }

    open func union(_ other: NSOrderedSet) {
        addObjects(from: other.array)
    }

    open func unionSet(_ other: Set<AnyHashable>) {
        for member in other { add(member.base) }
    }
}
