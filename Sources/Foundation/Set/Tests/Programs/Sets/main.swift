// SPDX-License-Identifier: Apache-2.0
// The program Sets: NSSet, NSMutableSet, NSCountedSet, NSNull and the bridging of Set on the Nashi
// target (Sources/Foundation/Set, docs/spec/Foundation/NSSet.md). The expected values are those
// of the memo's items and of what the oracle recorded for Foundation/NSSet, and what the
// implementation states where neither says (a table under many changes, the members of the
// class cluster's heads through a subclass). Without an argument it prints one line for every
// check that fails and, last, the number of checks made, which the test states. With an argument
// it reaches the member the argument names and must not come back.

import Foundation

final class KeyedCoder: NSCoder {
    override var allowsKeyedCoding: Bool { true }
}

func check(_ holds: Bool, _ what: String, line: Int32 = #line) {
    STCheck(holds ? 1 : 0, what, "main.swift", line)
}

func num(_ value: Int) -> NSNumber { NSNumber(value: value) }
func str(_ text: String) -> NSString { NSString(string: text) }
func set(_ texts: [String]) -> NSSet { NSSet(array: texts.map(str)) }
func counted(_ texts: [String]) -> NSCountedSet { NSCountedSet(array: texts.map(str)) }

func strings(_ objects: [Any]) -> [String] { objects.map { ($0 as? String) ?? "?" } }
func ints(_ objects: [Any]) -> [Int] { objects.map { ($0 as? NSNumber)?.intValue ?? -1 } }
func sorted(_ set: NSSet) -> [String] { strings(set.allObjects).sorted() }
func sorted(_ set: Set<AnyHashable>) -> [String] { set.map { ($0 as? String) ?? "?" }.sorted() }
func units(_ text: String) -> [Int] { text.utf16.map { Int($0) } }

/// A member that compares and hashes one integer, or a hash it is given, and counts the calls
/// it gets.
final class Box: NSObject {
    var value: Int
    let fixedHash: Int?
    var hashes = 0
    var comparisons = 0
    init(_ value: Int, hash: Int? = nil) {
        self.value = value
        fixedHash = hash
    }
    override var hash: Int {
        hashes += 1
        return fixedHash ?? value
    }
    override func isEqual(_ object: Any?) -> Bool {
        comparisons += 1
        return (object as? Box)?.value == value
    }
}

/// A member that counts its copies, each a new member equal to it, or that is its own copy.
final class Copied: NSObject, NSCopying {
    let value: Int
    let selfCopy: Bool
    var copies = 0
    init(_ value: Int, selfCopy: Bool = false) {
        self.value = value
        self.selfCopy = selfCopy
    }
    func copy(with zone: NSZone? = nil) -> Any {
        copies += 1
        return selfCopy ? self : Copied(value)
    }
    override func isEqual(_ object: Any?) -> Bool { (object as? Copied)?.value == value }
    override var hash: Int { value }
}

final class Bare: NSSet {}
final class BareMutable: NSMutableSet {}

// NSOrderedSet.md D4. A designated initializer can call super.init(capacity:).
final class OrderedLiteral: NSMutableOrderedSet {
    required init(arrayLiteral elements: Any...) {
        super.init(capacity: elements.count)
        addObjects(from: elements)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
}

// NSOrderedSet.md D1, K10. Only the six primitives can see this storage.
final class SeparateOrderedSet: NSMutableOrderedSet {
    private let storage = NSMutableOrderedSet()

    override var count: Int { storage.count }
    override func object(at idx: Int) -> Any { storage.object(at: idx) }
    override func index(of object: Any) -> Int { storage.index(of: object) }
    override func insert(_ object: Any, at idx: Int) { storage.insert(object, at: idx) }
    override func removeObject(at idx: Int) { storage.removeObject(at: idx) }
    override func replaceObject(at idx: Int, with object: Any) { storage.replaceObject(at: idx, with: object) }
}

struct Point: Hashable {
    let x: Int
}

if CommandLine.arguments.count > 1 {
    switch CommandLine.arguments[1] {
    case "bare-count": _ = STBareSet().count
    case "bare-member": _ = STBareSet().member(str("a"))
    case "bare-enumerator": _ = STBareSet().objectEnumerator()
    case "bare-init": _ = Bare(objects: str("a"))
    case "bare-add": STBareMutableSet().add(str("a"))
    case "bare-remove": STBareMutableSet().remove(str("a"))
    case "capacity": _ = NSMutableSet(capacity: -1)
    case "counted-capacity": _ = NSCountedSet(capacity: -1)
    case "nil-member": STNilMember()
    case "set-value-of-string": set(["a"]).setValue(num(1), forKey: "length")
    case "init-coder": _ = NSSet(coder: NSCoder())
    case "mutable-init-coder": _ = NSMutableSet(coder: NSCoder())
    case "counted-init-coder": _ = NSCountedSet(coder: NSCoder())
    case "encode-with": set(["a"]).encode(with: NSCoder())
    case "encode-keyed": set(["a"]).encode(with: KeyedCoder())
    case "null-init-coder": precondition(NSNull(coder: NSCoder()) === NSNull())
    case "null-encode-with": NSNull().encode(with: NSCoder())
    default: break
    }
    print("returned from", CommandLine.arguments[1])
    exit(0)
}

do {
    let ordered: OrderedLiteral = ["b", "a", "b"]
    check(strings(ordered.array) == ["b", "a"], "a subclass can initialize an ordered set with capacity")
}

do {
    let ordered = SeparateOrderedSet()
    ordered.add("c")
    ordered.addObjects(from: ["a", "b", "c"])
    let plain: NSOrderedSet = ["c", "a", "b"]
    check(strings(ordered.array) == ["c", "a", "b"], "add and addObjects populate subclass storage")
    check(ordered.firstObject as? String == "c" && ordered.lastObject as? String == "b", "subclass endpoints")
    check(ordered.isEqual(to: plain) && plain.isEqual(to: ordered), "equality reads either operand through its primitives")
    check(ordered.contains("a") && !ordered.contains("d"), "membership uses the subclass lookup")
    check(strings(ordered.objectEnumerator().allObjects) == ["c", "a", "b"], "enumeration reads subclass storage")
    check(ordered.index(ofObjectPassingTest: { value, _, _ in value as? String == "a" }) == 1, "search reads subclass storage")
    check(ordered.description == plain.description, "description reads subclass storage")
    check(strings(ordered.reversed.array) == ["b", "a", "c"], "reversal reads subclass storage")
    let copy = ordered.copy() as! NSOrderedSet
    ordered.exchangeObject(at: 0, withObjectAt: 2)
    check(strings(ordered.array) == ["b", "a", "c"] && copy.isEqual(to: plain), "exchange edits only the subclass receiver")
    ordered.sort(comparator: { ($0 as! NSString).compare($1 as! String) })
    check(strings(ordered.array) == ["a", "b", "c"], "sort writes back through subclass primitives")
    ordered[1] = "d"
    check(strings(ordered.array) == ["a", "d", "c"], "the subscript uses subclass replacement")
    ordered.union(plain)
    check(strings(ordered.array) == ["a", "d", "c", "b"], "union inserts through subclass primitives")
    ordered.minus(["a", "c"])
    check(strings(ordered.array) == ["d", "b"], "minus removes nonadjacent subclass members")
    ordered.intersect(plain)
    check(strings(ordered.array) == ["b"], "intersection filters subclass storage")
    ordered.removeAllObjects()
    check(ordered.count == 0, "removeAllObjects clears subclass storage")
}

// A2, A3: the order of the members is that of the buckets of the table.
do {
    let numbers = (1...8).map(num)
    check(ints(NSSet(array: numbers).allObjects) == [5, 1, 6, 2, 7, 3, 8, 4], "number members come out in the order of their buckets")
    check(ints(NSSet(array: numbers.reversed()).allObjects) == [5, 1, 6, 2, 7, 3, 8, 4], "whatever the order they were given in")
    check(strings(set(["a", "b", "c", "d", "e", "f", "g", "h"]).allObjects) == ["g", "c", "h", "d", "e", "a", "f", "b"], "string members come out in the order of their buckets")
    let m = NSMutableSet()
    for n in numbers { m.add(n) }
    check(ints(m.allObjects) == [5, 1, 6, 2, 7, 3, 8, 4], "a mutable set grows its table as members are added")
    m.remove(num(3))
    m.add(num(3))
    check(ints(m.allObjects) == [5, 1, 6, 2, 7, 3, 8, 4], "a member removed and added again takes its bucket back")
    let seven = NSMutableSet()
    for n in 1...7 { seven.add(num(n)) }
    check(ints(seven.allObjects) == [7, 3, 6, 2, 5, 1, 4] && ints(NSSet(array: (1...7).map(num)).allObjects) == [5, 1, 6, 2, 7, 3, 4], "a mutable set fills its table of seven buckets, a set made at once takes a larger one")
    let many = NSMutableSet()
    for n in 1...34 { many.add(num(n)) }
    let full = ints(many.allObjects)
    for n in 1...29 { many.remove(num(n)) }
    check(ints(many.allObjects) == full.filter { $0 > 29 }, "removing members leaves the buckets of the others as they were")
    let shrinking = NSCountedSet()
    for n in 1...13 { shrinking.add(num(n)) }
    for n in 1...10 { shrinking.remove(num(n)) }
    check(ints(shrinking.allObjects) == [13, 12, 11], "a counted set's table shrinks as members are removed")
    check(ints((seven.mutableCopy() as! NSMutableSet).allObjects) == [7, 3, 6, 2, 5, 1, 4], "a mutable copy of a mutable set keeps the size of its table")
    let boxes = (1...14).map { Box($0) }
    let grown = NSMutableSet()
    for box in boxes { grown.add(box) }
    check(boxes.map(\.hashes) == [4, 4, 4, 4, 3, 3, 3, 3, 2, 2, 2, 2, 2, 1], "growing the table at the 4th, 8th and 13th member sends hash again to every member, the new one included")
    let s = set(["a", "b", "c", "d", "e"])
    let order = strings(s.allObjects)
    var forIn: [String] = []
    for member in s { forIn.append((member as? String) ?? "?") }
    var block: [String] = []
    s.enumerateObjects { member, _ in block.append((member as? String) ?? "?") }
    var fast: [String] = []
    var iterator = NSFastEnumerationIterator(s)
    while let member = iterator.next() { fast.append((member as? String) ?? "?") }
    check(forIn == order && block == order && fast == order && strings(s.objectEnumerator().allObjects) == order, "every way of enumerating gives the members in the order of allObjects")
    check((s.anyObject() as? String) == order[0], "anyObject() is the first member")
    let c = counted(["a", "b", "a"])
    check(strings(c.objectEnumerator().allObjects) == strings(c.allObjects) && c.allObjects.count == 2, "a counted set enumerates each object once")
    check(NSSet().allObjects.isEmpty && NSSet().anyObject() == nil, "an empty set has no member")
    let big = NSMutableSet()
    for i in 0..<1000 { big.add(num(i)) }
    for i in stride(from: 0, to: 1000, by: 2) { big.remove(num(i)) }
    check(big.count == 500 && (0..<1000).allSatisfy { big.contains(num($0)) == ($0 % 2 == 1) }, "a table keeps its members through many removals")
    big.removeAllObjects()
    big.add(num(7))
    check(big.count == 1 && big.contains(num(7)), "a set emptied is used again")
}

// C1 to C13: creating.
do {
    check(NSSet().count == 0 && NSMutableSet().count == 0, "init() makes an empty set")
    let null = NSNull()
    check(NSSet(object: null).anyObject() is NSNull && (NSSet(object: str("a")).anyObject() as? String) == "a", "init(object:)")
    let first = NSMutableString(string: "a"), second = NSMutableString(string: "a")
    let fromArray = NSSet(array: [first, second])
    check(fromArray.count == 1 && (fromArray.anyObject() as AnyObject) === first, "of equal objects the first stays")
    let literal: NSSet = [first, second]
    check(literal.count == 1 && (literal.anyObject() as AnyObject) === first, "an array literal keeps the first of equal objects")
    check(NSSet(objects: first, second).count == 1 && (NSSet(objects: first, second).anyObject() as AnyObject) === first, "init(objects:) keeps the first of equal objects")
    check(NSSet(array: [num(1), NSNumber(value: 1.0), true, NSNumber(value: 0.0), NSNumber(value: -0.0)]).count == 2, "equal numbers are one member")
    check(NSSet(array: [num(1), str("1"), str("a"), str("A"), str("\u{e9}"), str("e\u{301}")]).count == 6, "a number and a string, or strings of different units, are different members")
    check(NSSet(array: [NSNull(), NSNull()]).count == 1 && NSSet(array: [set(["a"]), NSMutableSet(array: [str("a")])]).count == 1, "the null object and equal sets are one member")
    let objects: [AnyObject] = [str("a"), str("b"), str("c")]
    let counts = (0...3).map { n in objects.withUnsafeBufferPointer { NSSet(objects: $0.baseAddress!, count: n).count } }
    check(counts == [0, 1, 2, 3] && NSSet(objects: nil, count: 0).count == 0, "init(objects:count:) takes the first objects of the buffer")
    check(NSMutableSet(objects: nil, count: 0).isKind(of: NSMutableSet.self) && objects.withUnsafeBufferPointer { NSCountedSet(objects: $0.baseAddress!, count: 3) }.count == 3, "init(objects:count:) of the subclasses")
    check(NSSet(set: ["a", "b"]).count == 2 && NSSet(set: Set<AnyHashable>()).count == 0, "init(set:) from a Swift set")
    let source = NSMutableSet(array: [str("a"), str("b")])
    let fromObject = NSSet(set: source)
    source.add(str("c"))
    check(fromObject.count == 2 && !(fromObject is NSMutableSet) && NSMutableSet(set: fromObject).isKind(of: NSMutableSet.self), "init(set:) from an NSSet takes its members as they are")
    let immutable = set(["a", "b"])
    check(NSSet(set: immutable) !== immutable && NSSet(set: immutable).isEqual(immutable) && NSSet(set: counted(["a", "a"])).count == 1, "init(set:) makes another set")

    let copied = Copied(1), other = Copied(2)
    let deep = NSSet(set: [copied, other], copyItems: true)
    check(copied.copies == 1 && other.copies == 1 && (deep.member(copied) as AnyObject) !== copied, "copyItems true copies each member once")
    let selfCopied = Copied(3, selfCopy: true)
    let same = NSSet(set: [selfCopied], copyItems: true)
    check(selfCopied.copies == 1 && (same.anyObject() as AnyObject) === selfCopied, "a member whose copy is itself is held itself")
    let shallow = Copied(4)
    check((NSSet(set: [shallow], copyItems: false).anyObject() as AnyObject) === shallow && shallow.copies == 0, "copyItems false keeps the members")
    let text = NSMutableString(string: "a")
    let frozen = NSSet(set: [text], copyItems: true)
    text.append("b")
    check(!(frozen.anyObject() is NSMutableString) && (frozen.anyObject() as? String) == "a", "copyItems true makes a mutable string member immutable")

    check(NSSet(objects: num(1), str("a"), 2.5, true).count == 3 && NSSet(objects: []).count == 0, "init(objects:) of members of different types")
    check(NSMutableSet(capacity: 0).count == 0 && NSMutableSet(capacity: 1000).count == 0 && NSCountedSet(capacity: 1000).count == 0, "init(capacity:) makes an empty set")
    let grown = NSMutableSet(capacity: 1)
    for i in 0..<5 { grown.add(num(i)) }
    check(grown.count == 5, "a set grows beyond its capacity")
    let sized = NSMutableSet(capacity: 20), unsized = NSMutableSet()
    for i in 0...6 { sized.add(num(i)); unsized.add(num(i)) }
    check(ints(sized.allObjects) == [0, 5, 2, 4, 1, 6, 3] && ints(unsized.allObjects) == [0, 3, 6, 2, 5, 1, 4], "a capacity sizes the first table of a mutable set (N13)")
    let countedSized = NSCountedSet(capacity: 20), countedUnsized = NSCountedSet()
    for i in 0...6 { countedSized.add(num(i)); countedUnsized.add(num(i)) }
    check(ints(countedSized.allObjects) == [0, 5, 1, 6, 2, 3, 4] && ints(countedUnsized.allObjects) == [0, 5, 1, 6, 2, 3, 4], "a counted set grows past six members and its capacity sizes no table (N13)")
    let twice = (1...7).flatMap { [num($0), num($0)] }
    check(ints(NSCountedSet(array: twice).allObjects) == [5, 1, 6, 2, 7, 3, 4], "a counted set made of repeats grows by its members alone (A2)")
    let filled = NSMutableSet()
    for i in 1...7 { filled.add(num(i)) }
    let frozenCopy = filled.copy() as! NSSet
    check(ints(frozenCopy.allObjects) == [7, 3, 6, 2, 5, 1, 4] && !(frozenCopy is NSMutableSet), "the copy of a mutable set keeps its buckets and is immutable (A2, Q6)")
    let hinted = NSMutableSet(capacity: Int.max), hintedCounted = NSCountedSet(capacity: Int.max)
    hinted.add(num(1)); hintedCounted.add(num(1))
    check(hinted.count == 1 && hintedCounted.count == 1 && hintedCounted.count(for: num(1)) == 1, "a capacity beyond any table is a hint that sizes none")
    check(NSSet() === NSSet() && NSSet(array: []) === NSSet() && NSMutableSet() !== NSMutableSet(), "the empty immutable set is one object")
    let c = counted(["a", "b", "a", "a"])
    check(c.count == 2 && c.count(for: "a") == 3 && c.count(for: "b") == 1 && NSCountedSet(array: []).count == 0, "init(array:) of a counted set counts the repeats")
    check(NSCountedSet(set: ["a", "b"]).count(for: "a") == 1 && NSCountedSet(set: c as! Set<AnyHashable>).count(for: "a") == 1, "init(set:) of a counted set counts each member once")
    check(NSCountedSet().count == 0 && NSCountedSet(object: str("a")).count == 1 && NSCountedSet(objects: str("a"), str("a")).count(for: "a") == 2, "the inherited initializers of a counted set")
    check(NSSet(array: (0..<10000).map(num)).count == 10000 && NSSet(array: Array(repeating: str("x"), count: 10000)).count == 1, "ten thousand objects")
    let points = NSSet(array: [Point(x: 1), Point(x: 1), Point(x: 2)])
    check(points.count == 2 && points.anyObject() is Point, "values of a Hashable struct are members by their equality")
}

// L1 to L8, M12: membership.
do {
    let s = set(["a", "b", "c"])
    check(s.contains("b") && (s.member("b") as? String) == "b" && !s.contains("z") && s.member("z") == nil && !s.contains(""), "contains(_:) and member(_:)")
    check(!NSSet().contains("a") && NSSet().member("a") == nil, "an empty set holds nothing")
    let held = NSMutableString(string: "b")
    let withHeld = NSSet(array: [held, str("c")])
    check((withHeld.member(NSMutableString(string: "b")) as AnyObject) === held, "member(_:) answers the object held")
    let one = NSSet(array: [num(1)])
    check([NSNumber(value: 1.0), true, NSNumber(value: Int8(1)), 1, 1.0, true].allSatisfy { one.contains($0) } && !one.contains("1"), "a number is found by every equal number")
    let a = set(["a"])
    check(a.contains("a") && a.contains(NSMutableString(string: "a")) && !a.contains("A") && !set(["\u{e9}"]).contains("e\u{301}"), "a string is found by strings of the same units")
    let nan = NSNumber(value: Double.nan)
    check(NSSet(array: [nan]).contains(nan) && NSSet(array: [nan]).contains(NSNumber(value: Double.nan)) && NSSet(object: NSNull()).contains(NSNull()), "NaN and the null object are found")

    let member = Box(1)
    let single = NSSet(array: [member])
    member.hashes = 0
    member.comparisons = 0
    let equal = Box(1)
    check(single.contains(equal) && equal.comparisons == 1 && equal.hashes == 0 && member.comparisons == 0 && member.hashes == 0, "a set of one compares the object with its member and asks no hash")
    let colliding = Box(2, hash: 1)
    check(!single.contains(colliding) && colliding.comparisons == 1 && colliding.hashes == 0 && member.comparisons == 0, "an unequal object of the same hash is not found")
    check(single.contains(member) && member.comparisons == 0 && member.hashes == 0, "the member itself is found without a comparison")
    let wide = NSSet(array: [Box(1), Box(2)])
    let asked = Box(2)
    check(wide.contains(asked) && asked.hashes == 1, "a larger set hashes the object it looks for")
    check(NSSet(array: [Box(1, hash: 7), Box(2, hash: 7)]).count == 2 && NSSet(array: [Box(1), Box(1)]).count == 1, "the same hash with unequal objects makes two members")

    let changing = Box(1)
    let m = NSMutableSet()
    m.add(changing)
    changing.value = 2
    check(m.count == 1 && !m.contains(changing) && !m.contains(Box(1)) && !m.contains(Box(2)), "a member whose hash changed is not found")

    let c = NSCountedSet(capacity: 0)
    check(c.count(for: "a") == 0, "an object never added counts 0")
    c.add(str("a"))
    check(c.count(for: "a") == 1, "an object added once counts 1")
    c.add(str("a"))
    c.add(str("a"))
    check(c.count(for: "a") == 3 && c.count == 1 && c.contains("a") && (c.member("a") as? String) == "a" && c.allObjects.count == 1, "an object added three times counts 3 and is one member")
    let firstText = NSMutableString(string: "x"), secondText = NSMutableString(string: "x")
    let texts = NSCountedSet(capacity: 0)
    texts.add(firstText)
    texts.add(secondText)
    check(texts.count(for: NSMutableString(string: "x")) == 2 && (texts.member("x") as AnyObject) === firstText, "equal objects raise one counter, and the first added stays")
    let numbers = NSCountedSet(capacity: 0)
    numbers.add(num(1))
    numbers.add(num(1))
    check(numbers.count(for: 1.0) == 2, "a number is counted by every equal number")
}

// E1 to E9: enumerating.
do {
    let s = NSSet(array: (1...5).map(num))
    var seen: [Int] = []
    s.enumerateObjects { member, _ in seen.append((member as? NSNumber)?.intValue ?? -1) }
    check(seen.sorted() == [1, 2, 3, 4, 5], "enumerateObjects(_:) calls the block for each member")
    var calls = 0
    NSSet().enumerateObjects { _, _ in calls += 1 }
    counted(["a", "a", "b"]).enumerateObjects { _, _ in calls += 1 }
    check(calls == 2, "no call on an empty set, one per object of a counted set")
    for (stopAt, options) in [(1, NSEnumerationOptions()), (3, []), (1, .reverse), (3, .concurrent)] {
        var made = 0
        s.enumerateObjects(options: options) { _, stop in
            made += 1
            if made == stopAt { stop.pointee = true }
        }
        check(made == stopAt, "the stop flag ends block enumeration")
    }
    let eight = NSSet(array: (1...8).map(num))
    var plain: [Int] = [], reversed: [Int] = [], concurrent: [Int] = []
    eight.enumerateObjects { member, _ in plain.append((member as! NSNumber).intValue) }
    eight.enumerateObjects(options: .reverse) { member, _ in reversed.append((member as! NSNumber).intValue) }
    eight.enumerateObjects(options: [.concurrent, .reverse]) { member, _ in concurrent.append((member as! NSNumber).intValue) }
    check(reversed == plain && concurrent.sorted() == (1...8).map { $0 }, "the options change neither the members nor their order")

    let enumerator = set(["a", "b", "c"]).objectEnumerator()
    let answers = [enumerator.nextObject(), enumerator.nextObject(), enumerator.nextObject()].compactMap { $0 }
    check(answers.count == 3 && enumerator.nextObject() == nil && enumerator.nextObject() == nil, "an enumerator answers each member, then nil")
    let partly = set(["a", "b", "c"]).objectEnumerator()
    _ = partly.nextObject()
    check(partly.allObjects.count == 2 && partly.nextObject() == nil && set(["a", "b", "c"]).objectEnumerator().allObjects.count == 3, "allObjects of an enumerator takes what is left")
    check(NSSet().objectEnumerator().nextObject() == nil && counted(["a", "a", "a"]).objectEnumerator().allObjects.count == 1, "the enumerators of an empty and a counted set")
    var outliving: NSEnumerator? = nil
    do { outliving = set(["a", "b", "c"]).objectEnumerator() }
    check(outliving?.allObjects.count == 3, "an enumerator keeps its set")
    var forIn = 0
    for _ in set(["a", "b", "c"]) { forIn += 1 }
    for _ in NSSet() { forIn += 100 }
    for _ in counted(["a", "a"]) { forIn += 10 }
    for _ in set(["a", "b"]).objectEnumerator() { forIn += 1000 }
    check(forIn == 2013, "for-in over sets, a counted set and an enumerator")
    let two = set(["a", "b", "c"])
    var first = two.makeIterator(), second = two.makeIterator()
    var both = 0
    while first.next() != nil { both += 1 }
    while second.next() != nil { both += 1 }
    check(both == 6, "two iterators walk the set each")
    check(NSSet().underestimatedCount == 0 && two.underestimatedCount == 3 && counted(["a", "a", "b"]).underestimatedCount == 2 && NSMutableSet(set: ["a", "b", "c"]).underestimatedCount == 3, "underestimatedCount is the number of distinct members")
    check(two.map { $0 }.count == 3 && Array(two).count == 3 && two.filter { ($0 as? String) != "a" }.count == 2, "the Sequence members")

    let six = NSSet(array: (1...6).map(num))
    let even: (Any, UnsafeMutablePointer<ObjCBool>) -> Bool = { member, _ in (member as! NSNumber).intValue % 2 == 0 }
    let evens = six.objects(passingTest: even)
    check(evens.count == 3 && Set(evens.map { ($0 as! NSNumber).intValue }) == [2, 4, 6], "objects(passingTest:) keeps what passes")
    check(six.objects(options: [.concurrent, .reverse], passingTest: even).count == 3 && six.objects(passingTest: { _, _ in false }).isEmpty && six.objects(passingTest: { _, _ in true }).count == 6, "with options, none and all")
    var tested = 0
    let stopped = six.objects { _, stop in
        tested += 1
        stop.pointee = true
        return true
    }
    check(tested == 1 && stopped.count == 1, "the member of the call that stops is kept")
    var none = 0
    _ = NSSet().objects { _, _ in none += 1; return true }
    check(none == 0 && counted(["a", "a"]).objects(passingTest: { _, _ in true }).count == 1, "no call on an empty set, one member from a counted set")

    let sub = STEnumerated(members: set(["a", "b", "c"]) as! Set<AnyHashable>)
    var subCalls = 0
    sub.enumerateObjects { _, _ in subCalls += 1 }
    check(sub.plainEnumerations == 1 && subCalls == 3, "enumerateObjects(_:) reaches the subclass's override")
    sub.enumerateObjects(options: .reverse) { _, _ in subCalls += 1 }
    check(sub.optionEnumerations >= 1 && subCalls == 6, "enumerateObjects(options:using:) reaches the subclass's override")
}

// Q1 to Q10: equality, hash, copying.
do {
    let ab = set(["a", "b"])
    check(ab.isEqual(to: ["a", "b"]) && ab.isEqual(to: ["b", "a"]) && NSSet().isEqual(to: []) && !ab.isEqual(to: ["a"]) && !ab.isEqual(to: ["a", "b", "c"]) && !ab.isEqual(to: ["a", "B"]) && !ab.isEqual(to: []), "isEqual(to:)")
    let one = NSSet(array: [num(1)])
    check(one.isEqual(to: [1]) && one.isEqual(to: [1.0]) && !one.isEqual(to: [true]) && !one.isEqual(to: ["1"]), "isEqual(to:) with numbers")
    check(ab.isEqual(NSMutableSet(array: [str("a"), str("b")])) && ab == NSMutableSet(array: [NSMutableString(string: "a"), NSMutableString(string: "b")]) && ab.isEqual(ab), "equal to a mutable set of equal members")
    check(!ab.isEqual(([str("a"), str("b")] as NSArray)) && !ab.isEqual(nil), "not equal to an array or nil")
    check(counted(["a", "b"]).isEqual(ab) && ab.isEqual(counted(["a", "b"])), "a counted set of single objects equals the set")
    check(!counted(["a", "a"]).isEqual(set(["a"])) && !set(["a"]).isEqual(counted(["a", "a"])) && !counted(["a"]).isEqual(counted(["a", "a"])) && counted(["a", "a"]).isEqual(counted(["a", "a"])), "equality reads the counters")
    check(ab.hash == set(["b", "a"]).hash && set(["a"]).hash == set(["b"]).hash && counted(["a", "a"]).hash == set(["a"]).hash && NSSet().hash != set(["a"]).hash, "the hash is the number of distinct members")
    let growing = NSMutableSet(array: [str("a")])
    let before = growing.hash
    growing.add(str("b"))
    check(growing.hash != before, "the hash of a mutable set changes with its count")

    check(ab.copy() as AnyObject === ab, "the copy of an immutable set is itself")
    let m = NSMutableSet(array: [str("a")])
    let mCopy = m.copy() as AnyObject
    m.add(str("b"))
    check(mCopy !== m && !(mCopy is NSMutableSet) && (mCopy as? NSSet)?.count == 1 && ((mCopy as? NSSet)?.anyObject() as AnyObject) === (m.member("a") as AnyObject), "the copy of a mutable set is immutable and holds its members")
    let mutableCopy = ab.mutableCopy() as! NSMutableSet
    mutableCopy.add(str("c"))
    check(ab.count == 2 && mutableCopy.count == 3 && (m.mutableCopy() as AnyObject) !== m, "a mutable copy is a mutable set of its own")
    let c = counted(["a", "a", "a"])
    let cCopy = c.copy() as AnyObject, cMutableCopy = c.mutableCopy() as AnyObject
    c.add(str("a"))
    check((cCopy as? NSCountedSet)?.count(for: "a") == 3 && (cMutableCopy as? NSCountedSet)?.count(for: "a") == 3 && (cCopy as? NSSet)?.count == 1 && c.count(for: "a") == 4, "both copies of a counted set are counted sets with the counters")

    check(set(["a"]).isSubset(of: ["a", "b"]) && ab.isSubset(of: ["a", "b"]) && NSSet().isSubset(of: ["a"]) && NSSet().isSubset(of: []) && one.isSubset(of: [1.0]), "isSubset(of:)")
    check(!set(["a", "c"]).isSubset(of: ["a", "b"]) && !set(["a"]).isSubset(of: []) && !counted(["a", "a", "a"]).isSubset(of: ["a"]), "not a subset, a counted set by its counters")
    check(ab.intersects(["b", "c"]) && ab.intersects(Set(ab.allObjects.map { $0 as! AnyHashable })) && counted(["a"]).intersects(["a"]), "intersects(_:)")
    check(!ab.intersects(["c"]) && !ab.intersects([]) && !NSSet().intersects(["a"]) && !NSSet().intersects([]), "intersects nothing")
    check(Set([set(["a"]), set(["a"])]).count == 1 && [set(["a"]): 1][set(["a"])] == 1, "a set as an element and a key of Swift's collections")
}

// W1 to W4: deriving new sets.
do {
    let ab = set(["a", "b"])
    check(sorted(ab.adding(str("c"))) == ["a", "b", "c"] && ab.count == 2 && ab.adding(str("a")).count == 2 && NSSet().adding(str("a")).count == 1, "adding(_:)")
    check(ab.adding(NSNull()).count == 3 && ab.adding(NSNull()).contains(where: { $0.base is NSNull }), "adding the null object")
    check(ab.addingObjects(from: Set<AnyHashable>(["c", "d"])).count == 4 && ab.addingObjects(from: Set<AnyHashable>(["b", "c"])).count == 3 && ab.addingObjects(from: Set<AnyHashable>()).count == 2 && ab.addingObjects(from: Set<AnyHashable>(["a", "b"])).count == 2 && NSSet().addingObjects(from: Set<AnyHashable>(["a", "b"])).count == 2, "addingObjects(from:) a set")
    check(ab.addingObjects(from: [str("c"), str("c"), str("a")]).count == 3 && ab.addingObjects(from: [Any]()).count == 2, "addingObjects(from:) an array")
    let m = NSMutableSet(array: [str("a"), str("b")])
    let added = m.adding(str("c"))
    m.add(str("d"))
    check(sorted(added) == ["a", "b", "c"], "a derived set keeps its members after the receiver changes")
    check(counted(["a", "a", "a"]).adding(str("a")).count == 1 && counted(["a"]).adding(str("b")).count == 2, "deriving from a counted set")
    let mixed = NSSet(array: [num(1)]).adding(1.0)
    check(mixed.count == 1 && (mixed.first?.base as? Int) == nil && (mixed.first?.base as? Double) == nil, "an equal number adds nothing")
}

// T1 to T8: text.
do {
    check(set(["a"]).description == "{(\n    a\n)}" && NSSet().description == "{(\n)}", "the description of one member and of none")
    for (member, shown) in [(str("a b"), "\"a b\""), (str(""), "\"\""), (str("a-b"), "\"a-b\""), (str("a\"b"), "\"a\\\"b\""), (str("\u{e9}"), "\"\\U00e9\""), (str("a\nb"), "\"a\\nb\""), (num(1), "1"), (NSNumber(value: true), "1"), (NSNumber(value: -0.0), "-0"), (NSNumber(value: 2.5), "2.5"), (NSNull(), "<null>")] as [(AnyObject, String)] {
        check(NSSet(object: member).description == "{(\n    \(shown)\n)}", "a member is shown as the oracle shows it: \(shown)")
    }
    let controls: [(UInt16, [Int])] = [(0, [34, 34]), (1, [34, 1, 34]), (7, [34, 92, 97, 34]), (9, [34, 92, 116, 34]), (13, [34, 13, 34]), (31, [34, 31, 34]), (127, [34, 127, 34])]
    for (unit, shown) in controls {
        check(units(NSSet(object: NSString(characters: [unit], length: 1)).description) == [123, 40, 10, 32, 32, 32, 32] + shown + [10, 41, 125], "a control character is shown as the oracle shows it in a set: \(unit)")
    }
    check(NSDictionary(object: num(1), forKey: NSString(characters: [13], length: 1)).description == "{\n    \"\\r\" = 1;\n}", "a dictionary still writes the escape of a carriage return")
    let three = set(["a", "b", "c"])
    let order = strings(three.allObjects)
    check(three.description == "{(\n    " + order.joined(separator: ",\n    ") + "\n)}", "the members in the order of allObjects, separated by a comma, a line break and four spaces")
    check(NSSet(object: NSSet(object: set(["a"]))).description == "{(\n        {(\n                {(\n            a\n        )}\n    )}\n)}", "each level of nested sets adds its indent")
    check(NSSet(object: NSSet()).description == "{(\n        {(\n    )}\n)}", "a nested empty set")
    check(NSSet(object: NSDictionary(object: str("v"), forKey: str("k"))).description == "{(\n        {\n        k = v;\n    }\n)}", "a nested dictionary")
    let nested = NSSet(object: NSSet(object: str("a b")))
    check(nested.description(withLocale: nil) == nested.description && set(["a b"]).description(withLocale: nil) == set(["a b"]).description, "description(withLocale: nil) is the description")
    let decimal = NSSet(object: NSNumber(value: 1234.5))
    check(decimal.description(withLocale: Locale(identifier: "de_DE")) == "{(\n    1.234,5\n)}" && decimal.description(withLocale: Locale(identifier: "en_US_POSIX")) == decimal.description, "a number member is shown with the locale")
    check(NSMutableSet(array: [str("a")]).description == set(["a"]).description && counted(["a", "a", "a"]).description == set(["a"]).description && NSCountedSet().description == NSSet().description, "the mutable and the counted set read as the immutable one")
    check("\(three)" == three.description && String(describing: three) == three.description && String(reflecting: three) == three.description && three.debugDescription == three.description, "every rendering is the description")
    let mirror = set(["a", "b"]).customMirror
    check(mirror.displayStyle == .set && mirror.children.count == 2 && NSSet().customMirror.children.count == 0 && NSMutableSet(array: [str("a"), str("b")]).customMirror.children.count == 2, "the mirror is that of a Swift set")
}

// V1 to V5: the key-value members.
check((set(["a"]).value(forKey: "@count") as? NSNumber)?.intValue == 1,
      "value(forKey:) with @count reads the set count")
let lengths = set(["a"]).value(forKey: "length") as? NSSet
check(lengths?.count == 1 && lengths?.contains(num(1)) == true,
      "value(forKey:) returns a set containing the string length")
do {
    func dict(_ key: String, _ value: Int) -> NSMutableDictionary { NSMutableDictionary(object: num(value), forKey: str(key)) }
    let values = NSSet(array: [dict("k", 1), dict("k", 2), dict("other", 3)]).value(forKey: "k")
    check((values as? NSSet).map { Set(ints($0.allObjects)) } == [1, 2] && !(values is NSMutableSet), "value(forKey:) is an immutable set of the answers that are not nil")
    check((NSSet(array: [dict("other", 1)]).value(forKey: "k") as? NSSet)?.count == 0 && (NSSet().value(forKey: "k") as? NSSet)?.count == 0, "an empty set when no member answers")
    let c = NSCountedSet(capacity: 0)
    let d = dict("k", 5)
    c.add(d)
    c.add(d)
    check((c.value(forKey: "k") as? NSSet)?.count == 1 && !(c.value(forKey: "k") is NSCountedSet), "the answer for a counted set is not counted")
    check((NSSet(array: [dict("a", 1), dict("b", 2)]).value(forKey: "count") as? NSSet)?.count == 0, "a key goes to the members, even one the set answers itself")
    let members = [dict("a", 1), dict("b", 2)]
    NSSet(array: members).setValue(num(7), forKey: "k")
    check(members.allSatisfy { ($0.object(forKey: "k") as? NSNumber)?.intValue == 7 }, "setValue(_:forKey:) goes on to each member")
    NSSet(array: members).setValue(nil, forKey: "k")
    check(members.allSatisfy { $0.object(forKey: "k") == nil }, "setting nil removes the key from each member")
    NSSet().setValue(num(7), forKey: "zzz")
    check((NSSet().value(forKey: "zzz") as? NSSet)?.count == 0, "an empty set asks no member")
}

// M1 to M11: changing a mutable set.
do {
    let m = NSMutableSet(array: [str("a"), str("b")])
    m.add(str("c"))
    check(m.count == 3, "add(_:) of an absent object")
    m.add(str("a"))
    check(m.count == 3, "add(_:) of a member")
    let first = NSMutableString(string: "x"), second = NSMutableString(string: "x")
    let equal = NSMutableSet()
    equal.add(first)
    equal.add(second)
    check(equal.count == 1 && (equal.anyObject() as AnyObject) === first, "add(_:) keeps the first of equal objects")
    equal.add(NSNull())
    check(equal.count == 2 && equal.contains(NSNull()), "the null object is a member like any other")
    m.remove(str("c"))
    check(m.count == 2 && !m.contains("c"), "remove(_:) of a member")
    m.remove(str("z"))
    let empty = NSMutableSet()
    empty.remove(str("z"))
    check(m.count == 2 && empty.count == 0, "remove(_:) of an absent object does nothing")
    let numbers = NSMutableSet(array: [num(1)])
    numbers.remove(NSNumber(value: 1.0))
    check(numbers.count == 0, "remove(_:) of an equal object")

    let c = counted(["a", "a", "a", "b"])
    c.remove(str("a"))
    check(c.count(for: "a") == 2 && c.contains("a"), "remove(_:) of a counted set lowers the counter")
    c.remove(str("a"))
    c.remove(str("a"))
    c.remove(str("a"))
    check(c.count(for: "a") == 0 && !c.contains("a") && c.count == 1, "at 0 the object is gone, and removing it more does nothing")
    c.remove(str("z"))
    check(c.count == 1, "an object never added changes nothing")
    c.removeAllObjects()
    check(c.count == 0 && c.count(for: "b") == 0, "removeAllObjects() of a counted set")
    c.add(str("a"))
    check(c.count(for: "a") == 1, "a counted set emptied counts again from 1")
    let three = set(["a", "b", "c"]).mutableCopy() as! NSMutableSet
    three.removeAllObjects()
    check(three.count == 0, "removeAllObjects()")

    let adding = NSMutableSet(array: [str("a")])
    adding.addObjects(from: [str("b"), str("c"), str("b")])
    check(sorted(adding) == ["a", "b", "c"], "addObjects(from:)")
    let countedAdding = counted(["a"])
    countedAdding.addObjects(from: [str("a"), str("a"), str("b")])
    check(countedAdding.count(for: "a") == 3 && countedAdding.count(for: "b") == 1, "addObjects(from:) of a counted set counts each")

    func mutable(_ texts: [String]) -> NSMutableSet { NSMutableSet(array: texts.map(str)) }
    let union = mutable(["a", "b"])
    union.union(["b", "c"])
    let own = mutable(["a", "b"])
    own.union(own as! Set<AnyHashable>)
    check(sorted(union) == ["a", "b", "c"] && own.count == 2, "union(_:)")
    let countedUnion = counted(["a", "a"])
    countedUnion.union(["a", "b"])
    check(countedUnion.count(for: "a") == 3 && countedUnion.count(for: "b") == 1, "union(_:) of a counted set adds each member once")
    let minus = mutable(["a", "b"])
    minus.minus(["b", "c"])
    let all = mutable(["a", "b"])
    all.minus(["a", "b"])
    check(sorted(minus) == ["a"] && all.count == 0, "minus(_:)")
    let countedMinus = counted(["a", "a", "a"])
    countedMinus.minus(["a"])
    check(countedMinus.count(for: "a") == 2, "minus(_:) of a counted set takes one instance")
    let intersect = mutable(["a", "b"])
    intersect.intersect(["b", "c"])
    let disjoint = mutable(["a", "b"])
    disjoint.intersect([])
    check(sorted(intersect) == ["b"] && disjoint.count == 0, "intersect(_:)")
    let countedIntersect = counted(["a", "a", "a", "b"])
    countedIntersect.intersect(["a"])
    check(countedIntersect.count(for: "a") == 1 && countedIntersect.count(for: "b") == 0 && countedIntersect.count == 1, "intersect(_:) of a counted set leaves the smaller count")
    let replaced = mutable(["a", "b"])
    replaced.setSet(["c"])
    let cleared = mutable(["a"])
    cleared.setSet([])
    check(sorted(replaced) == ["c"] && cleared.count == 0, "setSet(_:)")
    let countedReplaced = counted(["a", "a", "a"])
    countedReplaced.setSet(["a", "b"])
    check(countedReplaced.count(for: "a") == 1 && countedReplaced.count(for: "b") == 1, "setSet(_:) of a counted set")

    let source = mutable(["a", "b"])
    let snapshot = source.copy() as! NSSet, array = source.allObjects, swift = source as! Set<String>
    source.removeAllObjects()
    check(snapshot.count == 2 && array.count == 2 && swift.count == 2, "copies made before a change keep the members")
    check(!(set(["a"]) is NSMutableSet) && (NSMutableSet() as NSSet) is NSMutableSet && (NSCountedSet() as NSSet) is NSMutableSet && (set(["a"]) as AnyObject as? NSMutableSet) == nil, "the kinds of the classes")
}

// B1 to B13: bridging.
do {
    let swift: Set<String> = ["a", "b"]
    let bridged = swift as NSSet
    check(bridged.count == 2 && bridged.contains("a") && bridged.anyObject() is NSString && !(bridged is NSMutableSet), "a Swift set as an NSSet")
    let objects = set(["a", "b"])
    check((objects as? Set<String>) == ["a", "b"] && (objects as? Set<Int>) == nil && (objects as? Set<AnyHashable>)?.count == 2 && (objects as? Set<NSString>)?.count == 2 && (objects as Set<NSObject>).count == 2, "an NSSet as Swift sets of each element type")
    let mixed = NSSet(array: [str("a"), num(1)])
    check((mixed as? Set<String>) == nil && (mixed as? Set<AnyHashable>)?.count == 2, "a set of mixed members")
    check((NSSet(object: NSNumber(value: 1.5)) as? Set<Int>) == nil && (NSSet(object: NSNumber(value: 1.5)) as? Set<Double>) == [1.5] && (NSSet(object: NSNumber(value: true)) as? Set<Bool>) == [true] && (NSSet(object: num(1)) as? Set<Int8>) == [1], "numbers convert as NSNumber does")
    let source = NSMutableSet(array: [str("a"), str("b")])
    let converted = source as! Set<String>
    source.add(str("c"))
    check(converted == ["a", "b"], "a conversion takes the members as they are")
    check((swift as NSSet as! Set<String>) == swift && (objects as! Set<NSString> as NSSet) === objects, "the round trips")
    let hashables: Set<AnyHashable> = [AnyHashable(1), AnyHashable(1.0)]
    check(hashables.count == 1 && (hashables as NSSet).count == 1 && ([AnyHashable(1), AnyHashable("1")] as Set<AnyHashable> as NSSet).count == 2, "AnyHashable elements")
    let one = Set<AnyHashable>([AnyHashable(1)]) as NSSet
    check(one.contains(AnyHashable(1)) && one.contains(AnyHashable(1.0)) && one.contains(AnyHashable(Int8(1))) && !one.contains(AnyHashable("1")), "a bridged set finds equal numbers")
    let decomposed = NSSet(array: [str("\u{e9}"), str("e\u{301}")])
    check(decomposed.count == 2 && (decomposed as! Set<String>).count == 1 && (decomposed as? Set<String>)?.count == 1 && (decomposed as! Set<NSString>).count == 2, "strings equal as String are one element")
    let points: Set<Point> = [Point(x: 1), Point(x: 2)]
    let pointSet = points as NSSet
    check(pointSet.count == 2 && pointSet.contains(Point(x: 1)) && (pointSet as! Set<Point>) == points, "a set of structs")
    check(bridged.isEqual(objects) && objects.isEqual(bridged) && bridged.hash == objects.hash && objects.isEqual(to: swift), "a bridged set equals a set of the same members")
    let hashable = AnyHashable(objects)
    check(hashable == AnyHashable(swift) && hashable == AnyHashable(Set<AnyHashable>(["a", "b"])) && hashable.base is NSSet && hashable.base is Set<AnyHashable>, "an NSSet as AnyHashable is a Swift set")
    check(bridged.copy() as AnyObject === bridged && (bridged.mutableCopy() as? NSMutableSet)?.count == 2, "the copies of a bridged set")
    let countedSource = counted(["a", "a"])
    check((countedSource as! Set<String>).count == 1 && ((countedSource as! Set<String>) as NSSet) as? NSCountedSet == nil, "a counted set as a Swift set")
    check((NSSet?.none.map { $0 as! Set<String> }) == nil && Set<String>._unconditionallyBridgeFromObjectiveC(nil).isEmpty, "an absent NSSet is an empty Set")
}

// Z1 to Z8: the null object.
do {
    let null = NSNull()
    check(NSNull() === null && null.isKind(of: NSNull.self) && null.isKind(of: NSObject.self), "NSNull() is one object")
    check(null.isEqual(NSNull()) && null == NSNull() && !null.isEqual(nil) && !null.isEqual(0) && !null.isEqual(false) && !null.isEqual("") && !null.isEqual([Any]()), "equal to itself alone")
    check(null.hash == NSNull().hash && null.hashValue == NSNull().hashValue && Set([NSNull(), NSNull()]).count == 1 && AnyHashable(null) == AnyHashable(NSNull()), "its hash")
    check(null.copy() as AnyObject === null && null.copy(with: nil) as AnyObject === null, "its copy is itself")
    check(null.description == "<null>" && "\(null)" == "<null>" && String(describing: null) == "<null>" && String(reflecting: null) == "<null>" && null.debugDescription == "<null>", "it is described as <null>")
    check(([null] as NSArray).description == "(\n    \"<null>\"\n)" && NSSet(object: null).description == "{(\n    <null>\n)}", "in an array it is quoted, in a set bare")
    let absent: Int? = nil
    check((absent as Any as AnyObject) === null && (null as Any as? Int) == nil && (null as Any as? String) == nil, "an absent optional bridges to it")
    let sendable: any Sendable = null
    check(sendable is NSNull, "it is Sendable")
}

// X1 to X5: together.
do {
    let words = NSCountedSet(array: ["the", "cat", "the", "and", "the", "and"].map(str))
    check(words.count == 3 && words.count(for: "the") == 3 && words.count(for: "and") == 2 && words.count(for: "dog") == 0, "counting words")
    check(NSSet(array: [set(["a"]), set(["a"])]).count == 1 && set(["a"]).isSubset(of: Set((["a", "b"] as NSSet).allObjects.map { $0 as! AnyHashable })), "sets of sets and subsets")
}

STObjectiveCChecks()
print("checks: \(STChecks())")
