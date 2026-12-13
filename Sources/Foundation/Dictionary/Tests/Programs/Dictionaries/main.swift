// SPDX-License-Identifier: Apache-2.0
// The program Dictionaries: NSDictionary, NSMutableDictionary, NSEnumerator and the bridging of
// Dictionary on the Nashi target (Sources/Foundation/Dictionary,
// docs/spec/Foundation/NSDictionary.md). The expected values are those of the memo's items and
// of what the oracle recorded for Foundation/NSDictionary, and what the
// implementation states where neither says (a table under many removals, the members of the
// class cluster's heads through a subclass). Without an argument it prints one line for every
// check that fails and, last, the number of checks made, which the test states. With an
// argument it reaches the member the argument names and must not come back.

import Foundation

func check(_ holds: Bool, _ what: String, line: Int32 = #line) {
    DTCheck(holds ? 1 : 0, what, "main.swift", line)
}

func num(_ value: Int) -> NSNumber { NSNumber(value: value) }
func str(_ text: String) -> NSString { NSString(string: text) }

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { str($0.0) as any NSCopying })
}

/// A mutable dictionary filled with setObject(_:forKey:) from NSString keys, in the order given.
func mutable(_ pairs: [(String, Any)]) -> NSMutableDictionary {
    let m = NSMutableDictionary()
    for (k, v) in pairs { m.setObject(v, forKey: str(k)) }
    return m
}

func strings(_ objects: [Any]) -> [String] { objects.map { ($0 as? String) ?? "?" } }
func ints(_ objects: [Any]) -> [Int] { objects.map { ($0 as? NSNumber)?.intValue ?? -1 } }

/// A key that counts the copies made of it, each of which is a new key equal to it.
final class Key: NSObject, NSCopying {
    let number: Int
    let copies: Count
    init(_ number: Int, _ copies: Count = Count()) {
        self.number = number
        self.copies = copies
    }
    func copy(with zone: NSZone? = nil) -> Any {
        copies.value += 1
        return Key(number, copies)
    }
    override func isEqual(_ object: Any?) -> Bool { (object as? Key)?.number == number }
    override var hash: Int { number }
}

/// A key whose copy is itself.
final class SelfKey: NSObject, NSCopying {
    let number: Int
    init(_ number: Int) { self.number = number }
    func copy(with zone: NSZone? = nil) -> Any { self }
    override func isEqual(_ object: Any?) -> Bool { (object as? SelfKey)?.number == number }
    override var hash: Int { number }
}

final class Count {
    var value = 0
}

final class Bare: NSDictionary {}
final class BareMutable: NSMutableDictionary {}

struct Plain {
    let x: Int
}

if CommandLine.arguments.count > 1 {
    switch CommandLine.arguments[1] {
    case "enumerator": _ = NSEnumerator().nextObject()
    case "capacity": _ = NSMutableDictionary(capacity: -1)
    case "objects-keys-lengths": _ = NSDictionary(objects: [num(1), num(2)], forKeys: [str("a")])
    case "shared-key-set": _ = NSMutableDictionary(sharedKeySet: NSObject())
    case "bare-count": _ = Bare().count
    case "bare-object": _ = Bare().object(forKey: "a")
    case "bare-keys": _ = Bare().keyEnumerator()
    case "bare-set": BareMutable().setObject(num(1), forKey: str("a"))
    case "bare-remove": BareMutable().removeObject(forKey: "a")
    case "file-size-object": _ = NSDictionary(object: NSObject(), forKey: str(FileAttributeKey.size.rawValue)).fileSize()
    default: break
    }
    print("returned from", CommandLine.arguments[1])
    exit(0)
}

// A2, A3: the order of the keys is that of the buckets of the table.
do {
    let numbers = (0...7).map { num($0) }
    check(ints(NSDictionary(objects: numbers, forKeys: numbers).allKeys) == [0, 5, 1, 6, 2, 7, 3, 4], "number keys come out in the order of their buckets")
    check(ints(NSDictionary(objects: numbers.reversed(), forKeys: numbers.reversed()).allKeys) == [0, 5, 1, 6, 2, 7, 3, 4], "whatever the order they were given in")
    let letters = ["a", "b", "c", "d", "e", "f", "g", "h"]
    check(strings(native(letters.map { ($0, num(1) as Any) }).allKeys) == ["g", "c", "h", "d", "e", "a", "f", "b"], "string keys come out in the order of their buckets")
    let m = mutable(["a", "b", "c", "d", "e"].map { ($0, num(1) as Any) })
    check(strings(m.allKeys) == ["d", "b", "e", "c", "a"], "a mutable dictionary grows its table as entries are added")
    m.removeObject(forKey: str("b"))
    m.setObject(num(2), forKey: str("b"))
    check(strings(m.allKeys) == ["d", "b", "e", "c", "a"], "a key removed and set again takes its bucket back")
    let t3 = NSDictionary(objects: [str("v3"), str("v1"), str("v2")], forKeys: [num(3), num(1), num(2)])
    check(t3.description == "{\n    3 = v3;\n    1 = v1;\n    2 = v2;\n}", "number keys are described in the order of their buckets")
    let d = native([("a", num(1)), ("b", num(2)), ("c", num(3)), ("d", num(4)), ("e", num(5))])
    var forIn: [String] = []
    for (k, _) in d { forIn.append((k as? String) ?? "?") }
    var block: [String] = []
    d.enumerateKeysAndObjects({ k, _, _ in block.append((k as? String) ?? "?") })
    var fast: [String] = []
    var iterator = NSFastEnumerationIterator(d)
    while let k = iterator.next() { fast.append((k as? String) ?? "?") }
    let keys = strings(d.allKeys)
    check(forIn == keys && block == keys && fast == keys && strings(d.keyEnumerator().allObjects) == keys, "every way of enumerating gives the keys in the order of allKeys")
    check(ints(d.objectEnumerator().allObjects) == ints(d.allValues) && zip(d.allKeys, d.allValues).allSatisfy { (d.object(forKey: $0) as? NSNumber) == ($1 as? NSNumber) }, "allValues and the value enumerator correspond to allKeys")
}

// C1, C2, Y1, Y2, C8: creating, and what becomes of keys.
do {
    let c1 = NSDictionary(objects: [num(1), num(2), num(3)], forKeys: [str("a"), str("b"), str("a")])
    check(c1.count == 2 && (c1.object(forKey: "a") as? NSNumber)?.intValue == 1, "of equal keys given at creation the first stays with its value")
    let first = num(1), second = NSNumber(value: 1.0)
    let c2 = NSDictionary(objects: [str("x"), str("y")], forKeys: [first, second])
    check(c2.count == 1 && (c2.object(forKey: first) as? String) == "x" && (c2.allKeys[0] as AnyObject) === first, "an integer and an equal double are one key, the first")
    let k1 = SelfKey(1), k2 = SelfKey(1)
    let y2 = NSMutableDictionary()
    y2.setObject(str("first"), forKey: k1)
    y2.setObject(str("second"), forKey: k2)
    check(y2.count == 1 && (y2.object(forKey: k1) as? String) == "second" && (y2.allKeys[0] as AnyObject) === k1, "setting a value for an equal key keeps the key and replaces the value")

    let key = Key(5)
    let set = NSMutableDictionary()
    set.setObject(num(1), forKey: key)
    check(key.copies.value == 1 && (set.allKeys[0] as AnyObject) !== key, "setObject(_:forKey:) copies the key")
    let subscripted = NSMutableDictionary()
    let key2 = Key(6)
    subscripted[key2] = num(1)
    check(key2.copies.value == 1, "the subscript copies the key")
    let key3 = Key(7)
    let made = NSDictionary(objects: [num(1)], forKeys: [key3])
    check(key3.copies.value == 1, "init(objects:forKeys:) copies the key")
    let stored = made.allKeys[0] as! Key
    let before = stored.copies.value
    check(made.copy() as AnyObject === made && stored.copies.value == before, "the copy of an immutable dictionary is itself")
    let mutableCopy = made.mutableCopy() as! NSMutableDictionary
    check((mutableCopy.allKeys[0] as AnyObject) === stored && stored.copies.value == before, "a mutable copy keeps the keys without copying them")
    let fromDictionary = NSDictionary(dictionary: made)
    check(stored.copies.value == before + 1 && (fromDictionary.allKeys[0] as AnyObject) !== stored, "init(dictionary:) copies the keys")
    let added = NSMutableDictionary()
    added.addEntries(from: made as! [AnyHashable: Any])
    check(stored.copies.value == before + 2, "addEntries(from:) copies the keys")
    let key4 = Key(8)
    let literal: NSDictionary = [key4: num(1)]
    check(key4.copies.value == 1 && literal.count == 1, "a dictionary literal copies the keys")
    let once = Key(9)
    _ = NSDictionary(object: num(1), forKey: once)
    check(once.copies.value == 1, "init(object:forKey:) copies the key")

    check(NSDictionary() === NSDictionary() && NSDictionary(objects: [], forKeys: []) === NSDictionary(), "the empty immutable dictionary is one object")
    check(NSMutableDictionary() !== NSMutableDictionary() && NSMutableDictionary().count == 0, "every empty mutable dictionary is its own")
    check(!(NSDictionary() as AnyObject is NSMutableDictionary) && !(native([("a", num(1))]) as AnyObject is NSMutableDictionary) && (NSMutableDictionary() as AnyObject is NSMutableDictionary), "only a mutable dictionary is an NSMutableDictionary")
    let fromMutable = NSDictionary(dictionary: mutable([("a", num(1))]))
    let mutableFromMutable = NSMutableDictionary(dictionary: mutable([("a", num(1))]))
    check(!(fromMutable as AnyObject is NSMutableDictionary) && (mutableFromMutable as AnyObject is NSMutableDictionary), "init(dictionary:) makes a dictionary of the class it is called on")
    let single = NSMutableDictionary(object: str("v"), forKey: str("k"))
    check(single.count == 1 && (single as AnyObject is NSMutableDictionary), "init(object:forKey:) of the mutable class")
    check(NSMutableDictionary(capacity: 0).count == 0 && NSMutableDictionary(capacity: 1000).count == 0, "init(capacity:) makes an empty dictionary")
    let grown = NSMutableDictionary(capacity: 2)
    for i in 0..<100 { grown.setObject(num(i), forKey: num(i)) }
    check(grown.count == 100 && (0..<100).allSatisfy { (grown.object(forKey: num($0)) as? NSNumber)?.intValue == $0 }, "a dictionary grows beyond its capacity")
}

// C6, C7: copying the values.
do {
    let value = Key(1)
    let source = native([("a", value)])
    let shallow = NSDictionary(dictionary: source as! [AnyHashable: Any], copyItems: false)
    check(value.copies.value == 0 && (shallow.object(forKey: "a") as AnyObject) === value, "copyItems false keeps the values")
    let deep = NSDictionary(dictionary: source as! [AnyHashable: Any], copyItems: true)
    check(value.copies.value == 1 && (deep.object(forKey: "a") as AnyObject) !== value, "copyItems true copies each value once")
    let inner = mutable([("deep", mutable([("x", num(1))]))])
    let outer = NSDictionary(dictionary: ["inner": inner], copyItems: true)
    let copiedInner = outer.object(forKey: "inner") as! NSDictionary
    check(!(copiedInner as AnyObject is NSMutableDictionary) && (copiedInner.object(forKey: "deep") as AnyObject is NSMutableDictionary), "the copy goes one level deep")
}

// L1, L2, L5, L6, L8, Y3, Y4: looking up.
do {
    let d = NSDictionary(objects: [str("int")], forKeys: [num(1)])
    let keys: [Any] = [NSNumber(value: 1.0), NSNumber(value: true), NSNumber(value: Int8(1)), 1, 1.0, true]
    check(keys.allSatisfy { (d.object(forKey: $0) as? String) == "int" } && d.object(forKey: "1") == nil, "a number key is found by every equal number")
    let precomposed = NSMutableDictionary()
    precomposed.setObject(num(1), forKey: str("\u{E9}"))
    check(precomposed.object(forKey: str("e\u{301}")) == nil && precomposed.object(forKey: str("\u{E9}")) != nil, "string keys are compared by their code units")
    check(precomposed.object(forKey: "\u{E9}") != nil && native([("ab", num(1))]).object(forKey: "a" + String("b".reversed())) != nil, "a String finds the NSString key of the same text")
    check(NSDictionary().object(forKey: "a") == nil && NSDictionary()["a"] == nil && native([("a", num(1))])[Plain(x: 1)] == nil, "a key that is not there is nil")
    let marker = NSObject()
    let found = native([("a", num(1))]).objects(forKeys: ["a", "x", "a"], notFoundMarker: marker)
    check(found.count == 3 && ints([found[0], found[2]]) == [1, 1] && (found[1] as AnyObject) === marker, "objects(forKeys:notFoundMarker:) puts the marker where a key is missing")
    check(native([("a", num(1))]).objects(forKeys: [], notFoundMarker: marker).isEmpty, "and answers nothing for no keys")
    let byValue = native([("a", num(1)), ("b", num(1)), ("c", num(2))])
    check(strings(byValue.allKeys(for: 1)).sorted() == ["a", "b"] && strings(byValue.allKeys(for: NSNumber(value: 1.0))).sorted() == ["a", "b"] && byValue.allKeys(for: 3).isEmpty, "allKeys(for:) answers the keys of equal values")
    let mutableKey = NSMutableString(string: "ab")
    let y3 = NSMutableDictionary()
    y3.setObject(num(1), forKey: mutableKey)
    mutableKey.append("c")
    check(y3.object(forKey: "ab") != nil && y3.object(forKey: "abc") == nil && (y3.allKeys[0] as? String) == "ab", "a key is copied, so changing the original changes nothing")
    let mixed = NSDictionary(objects: [str("string"), str("number")], forKeys: [str("1"), num(1)])
    check(mixed.count == 2 && (mixed.object(forKey: "1") as? String) == "string" && (mixed.object(forKey: num(1)) as? String) == "number", "keys of different classes are different keys")
}

// L4, M2: value(forKey:) and setValue(_:forKey:).
check((native([("a", num(1))]).value(forKey: "@count") as? NSNumber)?.intValue == 1,
      "value(forKey:) with @count reads the dictionary count")
do {
    let d = native([("a", num(1)), ("b", num(2)), ("count", num(9))])
    check((d.value(forKey: "a") as? NSNumber)?.intValue == 1 && (d.value(forKey: "count") as? NSNumber)?.intValue == 9 && d.value(forKey: "") == nil, "value(forKey:) looks a key without @ up")
    let m = mutable([("a", num(1))])
    m.setValue(num(2), forKey: "b")
    check(m.count == 2 && (m.object(forKey: "b") as? NSNumber)?.intValue == 2, "setValue(_:forKey:) sets")
    m.setValue(nil, forKey: "a")
    m.setValue(nil, forKey: "x")
    check(m.count == 1 && m.object(forKey: "a") == nil, "setValue(nil, forKey:) removes")
    m.setValue(num(5), forKey: "@x")
    check((m.object(forKey: "@x") as? NSNumber)?.intValue == 5, "setValue(_:forKey:) takes a key with @ as it is")
}

// M1, M3 to M7, M9, C11: changing a mutable dictionary.
do {
    let m = mutable([("a", num(1)), ("b", num(2))])
    m.addEntries(from: ["b": 20, "c": 30])
    check(strings(m.allKeys).sorted() == ["a", "b", "c"] && ints(["a", "b", "c"].map { m.object(forKey: $0)! }) == [1, 20, 30], "addEntries(from:) adds and replaces")
    m.addEntries(from: [:])
    check(m.count == 3, "addEntries(from:) of nothing")
    m.setDictionary(m as! [AnyHashable: Any])
    check(m.count == 3 && (m.object(forKey: "b") as? NSNumber)?.intValue == 20, "setDictionary(_:) with its own entries")
    m.setDictionary(["z": 1])
    check(strings(m.allKeys) == ["z"], "setDictionary(_:) replaces every entry")
    let r = mutable([("a", num(1)), ("b", num(2))])
    r.removeObjects(forKeys: ["a", "x", "a"])
    check(strings(r.allKeys) == ["b"], "removeObjects(forKeys:) skips missing and repeated keys")
    r.removeObject(forKey: "x")
    check(r.count == 1, "removeObject(forKey:) of a missing key")
    r.removeAllObjects()
    r.removeAllObjects()
    check(r.count == 0 && r.allKeys.isEmpty, "removeAllObjects()")
    r["k"] = num(1)
    r["k"] = nil
    r["none"] = nil
    check(r.count == 0, "the subscript with nil removes")
    let set = NSDictionary.sharedKeySet(forKeys: [str("a"), str("b"), str("a")])
    let shared = NSMutableDictionary(sharedKeySet: set)
    shared.setObject(num(1), forKey: str("a"))
    shared.setObject(num(2), forKey: str("z"))
    check(shared.count == 2 && shared.isEqual(mutable([("a", num(1)), ("z", num(2))])) && (shared.copy() as! NSDictionary).count == 2, "a dictionary of a shared key set holds keys in and outside the set")
    check(NSMutableDictionary(sharedKeySet: NSDictionary.sharedKeySet(forKeys: [])).count == 0, "an empty key set")
}

// A table under many changes behaves as Swift's own dictionary of the same changes.
do {
    let m = NSMutableDictionary()
    var reference: [Int: Int] = [:]
    var seed: UInt64 = 0x5DEECE66D
    var agrees = true
    for step in 0..<20000 {
        seed = seed &* 6364136223846793005 &+ 1442695040888963407
        let key = Int((seed >> 33) % 300)
        switch (seed >> 20) % 7 {
        case 0, 1, 2:
            m.setObject(num(step), forKey: num(key))
            reference[key] = step
        case 3, 4, 5:
            m.removeObject(forKey: num(key))
            reference[key] = nil
        default:
            agrees = agrees && (m.object(forKey: num(key)) as? NSNumber)?.intValue == reference[key]
        }
        if step % 4000 == 3999 {
            m.removeAllObjects()
            reference = [:]
        }
    }
    let keys = ints(m.allKeys)
    check(agrees && m.count == reference.count && Set(keys) == Set(reference.keys) && keys.count == reference.count, "many settings and removals agree with Swift's dictionary")
    check(reference.allSatisfy { (m.object(forKey: num($0.key)) as? NSNumber)?.intValue == $0.value }, "and every value is there")
}

// E: enumerating.
do {
    let d = native([("a", str("x")), ("b", str("y")), ("c", str("z"))])
    let e = d.keyEnumerator()
    var got: [String] = []
    while let x = e.nextObject() { got.append((x as? String) ?? "?") }
    check(got.sorted() == ["a", "b", "c"] && e.nextObject() == nil && e.nextObject() == nil, "an exhausted enumerator stays exhausted")
    let partial = d.objectEnumerator()
    check(partial.nextObject() != nil && partial.allObjects.count == 2 && partial.nextObject() == nil && partial.allObjects.isEmpty, "allObjects answers what is left")
    let m = mutable([("a", num(1)), ("b", num(2)), ("c", num(3))])
    let live = m.keyEnumerator()
    let iterator = m.makeIterator()
    m.setObject(num(4), forKey: str("d"))
    var returned = 0
    while live.nextObject() != nil { returned += 1 }
    var pairs = 0
    while iterator.next() != nil { pairs += 1 }
    check(returned == 4 && pairs == 4, "an enumerator and an iterator taken before an entry is added see it")
    m.setObject(num(5), forKey: str("e"))
    check(live.nextObject() == nil, "an exhausted enumerator does not see later entries")
    var stops = 0
    native((0..<5).map { ("k\($0)", num($0) as Any) }).enumerateKeysAndObjects({ _, _, stop in
        stops += 1
        if stops == 3 { stop.pointee = true }
    })
    check(stops == 3, "the stop flag ends block enumeration")
    let five = native((0..<5).map { ("k\($0)", num($0) as Any) })
    var forward: [String] = [], backward: [String] = [], unnamed = 0
    five.enumerateKeysAndObjects(options: []) { k, _, _ in forward.append(k as! String) }
    five.enumerateKeysAndObjects(options: .reverse) { k, _, _ in backward.append(k as! String) }
    five.enumerateKeysAndObjects(options: NSEnumerationOptions(rawValue: 1 << 20)) { _, _, _ in unnamed += 1 }
    check(backward == forward && unnamed == 5, "the options change neither the order nor the calls")
    var tuples: [String] = []
    for (k, v) in native([("a", num(1)), ("b", num(2))]) { tuples.append("\(k as! String)=\((v as! NSNumber).intValue)") }
    check(tuples.sorted() == ["a=1", "b=2"] && NSDictionary().makeIterator().next() == nil, "the entries as tuples")
    check(d.underestimatedCount == 3 && NSDictionary().underestimatedCount == 0 && d.map { $0.key as! String }.sorted() == ["a", "b", "c"] && Array(d).count == 3, "the Sequence members")
    var values: [String] = []
    for x in d.objectEnumerator() { values.append(x as! String) }
    var objectIterator = NSFastEnumerationIterator(d.objectEnumerator())
    var viaIterator: [String] = []
    while let x = objectIterator.next() { viaIterator.append(x as! String) }
    check(values.sorted() == ["x", "y", "z"] && viaIterator.sorted() == ["x", "y", "z"], "an enumerator as a Sequence and through NSFastEnumerationIterator")
    check(NSEnumerationOptions.concurrent.rawValue == 1 && NSEnumerationOptions.reverse.rawValue == 2 && NSSortOptions.concurrent.rawValue == 1 && NSSortOptions.stable.rawValue == 16 && ([.concurrent, .reverse] as NSEnumerationOptions).rawValue == 3, "the raw values of the options")
}

// S: sorting and filtering.
do {
    let d = native([("a", num(3)), ("b", num(1)), ("c", num(2))])
    var onlyValues = true
    let sorted = d.keysSortedByValue(comparator: { one, other in
        onlyValues = onlyValues && one is NSNumber && other is NSNumber
        return (one as! NSNumber).intValue < (other as! NSNumber).intValue ? .orderedAscending : ((one as! NSNumber).intValue > (other as! NSNumber).intValue ? .orderedDescending : .orderedSame)
    })
    check(strings(sorted) == ["b", "c", "a"] && onlyValues, "keys sorted by their values, the comparator given values")
    check(NSDictionary().keysSortedByValue(comparator: { _, _ in .orderedSame }).isEmpty, "of an empty dictionary")
    let ties = native((0..<8).map { ("k\($0)", num($0 % 2) as Any) })
    let order = strings(ties.allKeys)
    let stable = strings(ties.keysSortedByValue(options: .stable) { (($0 as! NSNumber).intValue < ($1 as! NSNumber).intValue) ? .orderedAscending : ((($0 as! NSNumber).intValue > ($1 as! NSNumber).intValue) ? .orderedDescending : .orderedSame) })
    let evens = order.filter { Int($0.dropFirst())! % 2 == 0 }, odds = order.filter { Int($0.dropFirst())! % 2 == 1 }
    check(stable == evens + odds, "keys of values that compare the same keep the dictionary's order")
    let tests = native([("a", num(1)), ("b", num(2)), ("c", num(3)), ("d", num(4))])
    let even = tests.keysOfEntries(passingTest: { _, v, _ in (v as! NSNumber).intValue % 2 == 0 })
    check(even == Set([AnyHashable("b"), AnyHashable("d")]), "keysOfEntries(passingTest:) answers the keys as AnyHashable of their strings")
    var calls = 0
    let stopped = tests.keysOfEntries(options: .concurrent) { _, _, stop in
        calls += 1
        stop.pointee = true
        return true
    }
    check(stopped.count == 1 && calls == 1, "the stop flag ends the test")
}

// Q: equality and hash.
do {
    let one = native([("a", num(1))])
    check(one.isEqual(to: ["a": 1]) && one.isEqual(to: ["a": 1.0]) && one.isEqual(to: ["a": true]) && !one.isEqual(to: ["a": "1"]) && !one.isEqual(to: ["a": 1, "b": 2]) && !one.isEqual(to: [:]) && NSDictionary().isEqual(to: [:]), "isEqual(to:) compares the entries")
    let m = mutable([("a", num(1))])
    check(one.isEqual(m) && m.isEqual(one) && one == m && !one.isEqual(NSArray()) && !one.isEqual(nil), "isEqual(_:) across the classes and with other objects")
    check(one.hash == m.hash && one.hash == native([("b", num(2))]).hash && NSDictionary().hash != one.hash, "the hash is the count")
    let before = m.hash
    m.setObject(num(2), forKey: str("b"))
    check(m.hash != before && m.hash == 2, "the hash of a mutable dictionary follows its count")
    let nestedMutable = native([("x", mutable([("y", num(1))]))])
    check(nestedMutable.isEqual(native([("x", native([("y", num(1))]))])), "values are compared with isEqual")
    let copy = m.copy() as AnyObject
    m.setObject(num(3), forKey: str("c"))
    check(copy !== m && !(copy is NSMutableDictionary) && (copy as! NSDictionary).count == 2, "the copy of a mutable dictionary is immutable and its own")
    let mutableCopy = one.mutableCopy() as! NSMutableDictionary
    mutableCopy.setObject(num(2), forKey: str("z"))
    check(one.count == 1 && mutableCopy.count == 2, "a mutable copy is its own")
}

// T: text.
do {
    check(native([("b", num(2)), ("a", num(1))]).description == "{\n    a = 1;\n    b = 2;\n}", "string keys are described in their order")
    check(NSDictionary().description == "{\n}", "the empty dictionary")
    check(native([("a", native([("b", num(1))]))]).description == "{\n    a =     {\n        b = 1;\n    };\n}", "a nested dictionary")
    let pair = DTPair()
    let parts: [Any] = [str("a"), str("a b"), NSNumber(value: 2.5), native([("k", str("v"))])]
    check(native([("a", pair)]).description == "{\n    a =     (\n        x,\n        y\n    );\n}", "an array value is described as an array (T1)")
    check((["k": [1, 2]] as NSDictionary).description == "{\n    k =     (\n        1,\n        2\n    );\n}", "and so is a bridged one")
    check(NSArray().description == "(\n)" && DTDescribeArray(parts, 1) == "    (\n        a,\n        \"a b\",\n        \"2.5\",\n                {\n            k = v;\n        }\n    )", "an array's own description, one level in")
    check(native([("a", DTDescribed())]).description == "{\n    a = D;\n}" && ([DTDescribed()] as NSArray).description == "(\n    D\n)", "an object of its own is described by description alone")
    let quoted: [(String, String)] = [("hello world", "\"hello world\""), ("", "\"\""), ("a-b", "\"a-b\""), ("a_b", "\"a_b\""), ("aB9", "aB9"), ("a.b", "\"a.b\""), ("1", "1"), ("\u{E9}", "\"\\U00e9\""), ("a\"b", "\"a\\\"b\""), ("a\nb", "\"a\\nb\"")]
    check(quoted.allSatisfy { native([("k", str($0.0))]).description == "{\n    k = \($0.1);\n}" }, "string values are quoted unless they are letters and digits of ASCII")
    check(quoted.allSatisfy { native([($0.0, num(1))]).description == "{\n    \($0.1) = 1;\n}" }, "and string keys too")
    check(native([("k", NSNumber(value: 1.5))]).description == "{\n    k = \"1.5\";\n}" && native([("k", NSNumber(value: -0.0))]).description == "{\n    k = \"-0\";\n}", "number values are quoted as their text is")
    let nested = native([("a", native([("b", num(1))]))])
    check(nested.description(withLocale: nil, indent: 1) == "    {\n        a =         {\n            b = 1;\n        };\n    }", "an indent of one level")
    let far = nested.description(withLocale: nil, indent: -1)
    let spaces = String(repeating: " ", count: 400)
    check(far == spaces + "{\n" + spaces + "    a = " + spaces + "{\n" + spaces + "    b = 1;\n" + spaces + "};\n" + spaces + "}", "at most 100 levels of indent")
    check(native([("a", NSNumber(value: 1.5))]).description(withLocale: Locale(identifier: "de_DE")) == "{\n    a = \"1.5\";\n}", "a locale does not change a number")
    check(NSDictionary(objects: [num(1), num(2)], forKeys: [str("a"), num(1)]).description == "{\n    a = 1;\n    1 = 2;\n}", "keys of mixed classes are described in the order of their buckets")
    check(native([("b", str("y")), ("a", str("x"))]).descriptionInStringsFileFormat == "\"b\" = \"y\";\n\"a\" = \"x\";\n", "the strings file format in the dictionary's order")
    check(NSDictionary().descriptionInStringsFileFormat == "" && native([("a", num(1))]).descriptionInStringsFileFormat == "\"a\" = 1;\n" && native([("k", str("a\"b\nc"))]).descriptionInStringsFileFormat == "\"k\" = \"a\\\"b\\nc\";\n", "every key and string is quoted there")
    let d = native([("a", num(1))])
    check(d.debugDescription == d.description && String(describing: d) == d.description, "debugDescription and String(describing:)")
    let mirror = native([("a", num(1)), ("b", num(2))]).customMirror
    check(mirror.children.count == 2 && mirror.displayStyle == .dictionary && mirror.children.allSatisfy { $0.label == nil } && NSDictionary().customMirror.children.isEmpty, "the mirror")
}

// B: bridging.
do {
    let d = ["a": 1, "b": 2] as NSDictionary
    check(d.count == 2 && (d.object(forKey: "a") as? NSNumber)?.intValue == 1 && d.allKeys.allSatisfy { $0 is NSString } && d.copy() as AnyObject === d, "a Swift dictionary as an NSDictionary")
    let n = native([("a", num(1)), ("b", num(2))])
    check((n as? [String: Int]).map { $0 == ["a": 1, "b": 2] } == true && (n as? [String: String]) == nil && (n as? [String: Any])?.count == 2 && (n as? [Int: Int]) == nil && (n as! [NSString: NSNumber]).count == 2, "an NSDictionary cast to dictionaries of Swift types")
    check((native([("a", NSNumber(value: 1.5))]) as? [String: Int]) == nil && (native([("a", NSNumber(value: 1.5))]) as? [String: Double]) == ["a": 1.5] && (native([("a", NSNumber(value: true))]) as? [String: Bool]) == ["a": true] && (native([("a", NSNumber(value: true))]) as? [String: Int]) == ["a": 1], "values convert as numbers do")
    let source = mutable([("a", num(1)), ("b", num(2))])
    let swift = source as! [String: Int]
    source.setObject(num(10), forKey: str("a"))
    source.setObject(num(3), forKey: str("c"))
    check(swift.count == 2 && swift["a"] == 1, "a Swift dictionary does not follow its mutable source")
    let roundTrip: [String: Int] = ["x": 1, "y": 2]
    check((roundTrip as NSDictionary as! [String: Int]) == roundTrip, "a round trip")
    let anyKeys: [AnyHashable: Any] = [1: "int", "1": "string"]
    let bridged = anyKeys as NSDictionary
    check(bridged.count == 2 && (bridged.object(forKey: num(1)) as? String) == "int" && (bridged.object(forKey: "1") as? String) == "string", "AnyHashable keys as objects")
    let byNumber = NSDictionary(objects: [str("v")], forKeys: [num(1)]) as! [AnyHashable: Any]
    check(byNumber[AnyHashable(1)] != nil && byNumber[AnyHashable(1.0)] != nil && byNumber[AnyHashable(Int8(1))] != nil, "an NSNumber key as AnyHashable")
    let structs = ["a": Plain(x: 7)] as NSDictionary
    check(structs.count == 1 && (structs.object(forKey: "a") as? Plain)?.x == 7 && (structs.allValues[0] as? Plain)?.x == 7, "values of a struct")
    let same = native([("a", num(1)), ("b", num(2))])
    check(d.isEqual(same) && same.isEqual(d) && d.hash == same.hash, "a Swift dictionary equals an NSDictionary of the same entries")
    check(NSDictionary(dictionary: ["a": 1, "b": 2]).count == 2 && NSDictionary(dictionary: same).isEqual(same), "init(dictionary:) of both kinds")
    let target = NSMutableDictionary()
    target.addEntries(from: ["k" as AnyHashable: 1])
    check((target.allKeys[0] as AnyObject) is NSString && target.object(forKey: str("k")) != nil, "an AnyHashable key reaches Objective-C as the object of its value")
    let empty: [String: Int] = [:]
    check((empty as NSDictionary).count == 0 && (NSDictionary() as! [String: Int]).isEmpty, "empty dictionaries")
}

// The hash of a String as an NSString is that of an NSString of the same text.
do {
    let texts = ["a", "pear", "nashi 梨 🍐", String(repeating: "abcdefghij", count: 15), String(repeating: "梨🍐", count: 60)]
    check(texts.allSatisfy { ($0 + String("".reversed()) as NSString).hash == NSString(string: $0).hash }, "the hash of a String as an NSString")
    let keyed = native([("pear", num(1))])
    check((keyed.object(forKey: "pe" + String("ra".reversed())) as? NSNumber)?.intValue == 1, "a String finds an NSString key")
}

// F9, F10: the file attributes.
do {
    var entries: [String: Any] = [:]
    entries[FileAttributeKey.size.rawValue] = 1201
    entries[FileAttributeKey.type.rawValue] = FileAttributeType.typeRegular.rawValue
    entries[FileAttributeKey.posixPermissions.rawValue] = 420
    entries[FileAttributeKey.ownerAccountID.rawValue] = 501
    entries[FileAttributeKey.ownerAccountName.rawValue] = "owner"
    entries[FileAttributeKey.groupOwnerAccountID.rawValue] = 20
    entries[FileAttributeKey.groupOwnerAccountName.rawValue] = "group"
    entries[FileAttributeKey.systemFileNumber.rawValue] = 7777
    entries[FileAttributeKey.systemNumber.rawValue] = 3333
    entries[FileAttributeKey.hfsTypeCode.rawValue] = 0x41424344
    entries[FileAttributeKey.hfsCreatorCode.rawValue] = 0x45464748
    entries[FileAttributeKey.creationDate.rawValue] = Date(timeIntervalSinceReferenceDate: 1000)
    entries[FileAttributeKey.modificationDate.rawValue] = Date(timeIntervalSinceReferenceDate: 2000)
    entries[FileAttributeKey.extensionHidden.rawValue] = true
    entries[FileAttributeKey.immutable.rawValue] = false
    entries[FileAttributeKey.appendOnly.rawValue] = true
    let d = NSDictionary(dictionary: entries)
    check(d.fileSize() == 1201 && d.fileType() == "NSFileTypeRegular" && d.filePosixPermissions() == 420 && d.fileOwnerAccountID()?.intValue == 501 && d.fileOwnerAccountName() == "owner" && d.fileGroupOwnerAccountID()?.intValue == 20 && d.fileGroupOwnerAccountName() == "group", "the file attributes of numbers and strings")
    check(d.fileSystemFileNumber() == 7777 && d.fileSystemNumber() == 3333 && d.fileHFSTypeCode() == 0x41424344 && d.fileHFSCreatorCode() == 0x45464748, "the file numbers and codes")
    check(d.fileCreationDate()?.timeIntervalSinceReferenceDate == 1000 && d.fileModificationDate()?.timeIntervalSinceReferenceDate == 2000 && d.fileExtensionHidden() && !d.fileIsImmutable() && d.fileIsAppendOnly(), "the dates and flags")
    let e = NSDictionary()
    check(e.fileSize() == 0 && e.fileType() == nil && e.fileCreationDate() == nil && e.fileModificationDate() == nil && e.filePosixPermissions() == 0 && e.fileOwnerAccountID() == nil && e.fileOwnerAccountName() == nil && e.fileGroupOwnerAccountID() == nil && e.fileGroupOwnerAccountName() == nil && !e.fileExtensionHidden() && !e.fileIsImmutable() && !e.fileIsAppendOnly() && e.fileSystemFileNumber() == 0 && e.fileSystemNumber() == 0 && e.fileHFSTypeCode() == 0 && e.fileHFSCreatorCode() == 0, "the answers for missing keys")
    let size = FileAttributeKey.size.rawValue
    check(NSDictionary(dictionary: [size: -1]).fileSize() == UInt64.max && NSDictionary(dictionary: [size: 2.5]).fileSize() == 2 && NSDictionary(dictionary: [size: "12"]).fileSize() == 12, "the size from a negative number, a fraction and a string")
}

// F11: the attributes FileManager answers, keyed by FileAttributeKey, as an NSDictionary.
do {
    let keyed: [FileAttributeKey: Any] = [.size: 7, .type: FileAttributeType.typeRegular, .posixPermissions: 420]
    let d = keyed as NSDictionary
    check(d.allKeys.allSatisfy { $0 is NSString } && (d.object(forKey: "NSFileSize") as? NSNumber)?.intValue == 7 && (d.object(forKey: "NSFileType") as? String) == "NSFileTypeRegular", "a FileAttributeKey and a FileAttributeType reach Objective-C as their strings")
    check(d.fileSize() == 7 && d.fileType() == FileAttributeType.typeRegular.rawValue && d.filePosixPermissions() == 420, "and the accessors read them")
    let back = d as? [FileAttributeKey: Any]
    check(back?.count == 3 && (back?[.size] as? Int) == 7 && (back?[.type] as? FileAttributeType) == .typeRegular && ((NSDictionary(object: num(7), forKey: str("NSFileSize")) as? [FileAttributeKey: Any])?[.size] as? Int) == 7, "and come back from their strings")
    check((NSDictionary(object: str("NSFileTypeDirectory"), forKey: str("k")).object(forKey: "k") as? FileAttributeType) == .typeDirectory, "an NSString as a FileAttributeType")
    let url = URL(fileURLWithPath: "/tmp/nashi-dictionaries-\(UInt64.random(in: 0...UInt64.max)).txt")
    defer { try? FileManager.default.removeItem(at: url) }
    try? Data("1234567".utf8).write(to: url)
    let attributes = ((try? FileManager.default.attributesOfItem(atPath: url.path)) ?? [:]) as NSDictionary
    check(attributes.fileSize() == 7 && attributes.fileType() == FileAttributeType.typeRegular.rawValue, "the attributes of a file of seven bytes")
}

// D19 to D21: Swift's block enumeration reaches the Objective-C methods a subclass overrides.
do {
    let sub = DTEnumerated(entries: native([("a", num(1)), ("b", num(2)), ("c", num(3))]) as! [AnyHashable: Any])
    var calls = 0
    sub.enumerateKeysAndObjects { _, _, _ in calls += 1 }
    check(sub.plainEnumerations == 1 && calls == 3, "enumerateKeysAndObjects(_:) reaches the subclass's override")
    let plain = sub.plainEnumerations
    sub.enumerateKeysAndObjects(options: .reverse) { _, _, _ in calls += 1 }
    check(sub.plainEnumerations == plain && sub.optionEnumerations >= 1 && calls == 6, "enumerateKeysAndObjects(options:using:) reaches the subclass's override")
    let lookups = sub.lookups
    var stopped = 0
    sub.enumerateKeysAndObjects { _, _, stop in
        stopped += 1
        stop.pointee = ObjCBool(stopped == 2)
    }
    check(stopped == 2 && sub.lookups > lookups, "block enumeration of a subclass stops at the flag and reads through objectForKey:")
}

// F1 to F8: property lists in files.
func code(_ body: () throws -> Void) -> Int? {
    do {
        try body()
        return nil
    } catch {
        return (error as NSError).domain == NSCocoaErrorDomain ? (error as NSError).code : -1
    }
}

do {
    let place = "/tmp/nashi-dictionaries-\(UInt64.random(in: 0...UInt64.max)).plist"
    let url = URL(fileURLWithPath: place), missing = URL(fileURLWithPath: "/nonexistent/nashi-dictionaries.plist")
    defer { try? FileManager.default.removeItem(at: url) }

    let list: NSDictionary = ["s": "a", "n": 7, "b": true, "inner": ["k": ["x"]] as [String: Any]]
    check(code { try list.write(to: url) } == nil && (try? Data(contentsOf: url))?.starts(with: Array("<?xml ve".utf8)) == true, "f2_first_bytes: write(to:) writes XML")
    check((try? NSDictionary(contentsOf: url, error: ())) == list, "f1_write_read_round_trip")
    check(NSDictionary(object: num(1), forKey: str("a")).write(to: url, atomically: false) && NSDictionary(contentsOf: url) == ["a": 1], "f5_write_url_atomic_false")
    check(NSDictionary(object: num(2), forKey: str("a")).write(to: url, atomically: true) && NSDictionary(contentsOf: url) == ["a": 2], "f5_write_url_atomic_true")
    check(NSDictionary(object: num(3), forKey: str("a")).write(toFile: place, atomically: false) && NSDictionary(contentsOfFile: place) == ["a": 3], "f5_write_file_atomic_false")
    check(NSDictionary(object: num(4), forKey: str("a")).write(toFile: place, atomically: true) && NSDictionary(contentsOfFile: place) == ["a": 4], "f5_write_file_atomic_true")

    let invalid = NSDictionary(object: str("a"), forKey: num(1))
    check(code { try invalid.write(to: url) } == 3851 && !invalid.write(to: url, atomically: true) && !invalid.write(toFile: place, atomically: false)
          && NSDictionary(contentsOf: url) == ["a": 4], "f4_write_number_key: a dictionary that is no property list leaves the file as it was")
    check(code { try list.write(to: missing) } == 4 && !list.write(to: missing, atomically: true) && !list.write(toFile: missing.path, atomically: false),
          "a directory that is not there")
    check(code { _ = try NSDictionary(contentsOf: missing, error: ()) } == 260 && NSDictionary(contentsOf: missing) == nil && NSDictionary(contentsOfFile: missing.path) == nil,
          "f7_missing")
    for (what, contents) in [("f7_hello", "hello"), ("f7_array_root", "(a)")] {
        try! Data(contents.utf8).write(to: url)
        check(code { _ = try NSDictionary(contentsOf: url, error: ()) } == 259 && NSDictionary(contentsOf: url) == nil && NSDictionary(contentsOfFile: place) == nil
              && NSMutableDictionary(contentsOfFile: place) == nil, what)
    }
    check(code { try list.write(to: url) } == nil, "the list again")
    for (what, read) in [("f8_mutable_contentsOf", NSMutableDictionary(contentsOf: url)), ("the same of an NSDictionary", NSDictionary(contentsOfFile: place))] {
        check(read is NSMutableDictionary && read?["inner"] is NSMutableDictionary && !(read?["s"] is NSMutableString), what)
    }
    check(NSDictionary().write(toFile: place, atomically: true) && NSDictionary(contentsOfFile: place)?.count == 0, "an empty dictionary")
    let grown = NSMutableDictionary(contentsOfFile: place)
    grown?.setObject("b", forKey: str("a"))
    check(grown == ["a": "b"], "a mutable dictionary from an empty one grows")
}

DTObjectiveCChecks()
print("checks: \(DTChecks())")
