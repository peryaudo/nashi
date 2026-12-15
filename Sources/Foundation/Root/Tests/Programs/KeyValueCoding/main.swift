// SPDX-License-Identifier: Apache-2.0
import Foundation

class WriteOnly: NSObject {
    var keys: [String] = []
    var received: [Any?] = []

    override func setValue(_ value: Any?, forUndefinedKey key: String) {
        keys.append(key)
        received.append(value)
    }
}

final class WithGetters: WriteOnly {
    @objc var items: NSArray { ["original"] }
    @objc var tags: NSSet { ["original"] }
    @objc var ordered: NSOrderedSet { NSOrderedSet(array: ["original"]) }
}

final class Scalar: NSObject {
    @objc var number = 1
    @objc var uint32: UInt32 = 0
    @objc var uint: UInt = 0
    @objc var range = NSRange(location: 1, length: 2)
}

final class WithSetter: NSObject {
    var writes = 0
    @objc var items: NSArray = NSMutableArray() {
        didSet { writes += 1 }
    }
}

if let argument = CommandLine.arguments.dropFirst().first {
    switch argument {
    case "read": _ = NSObject().value(forKey: "missing")
    case "proxyCount": _ = WriteOnly().mutableArrayValue(forKey: "items").count
    case "proxyAdd": WriteOnly().mutableArrayValue(forKey: "items").add("a")
    case "proxyInsert": WriteOnly().mutableArrayValue(forKey: "items").insert("a", at: 0)
    case "setProxyCount": _ = WriteOnly().mutableSetValue(forKey: "tags").count
    case "orderedProxyCount": _ = WriteOnly().mutableOrderedSetValue(forKey: "ordered").count
    case "setProxyAdd": WriteOnly().mutableSetValue(forKey: "tags").add("a")
    case "orderedProxyAdd": WriteOnly().mutableOrderedSetValue(forKey: "ordered").add("a")
    case "setProxyAddThenCount":
        let proxy = WriteOnly().mutableSetValue(forKey: "tags")
        proxy.add("a")
        _ = proxy.count
    case "orderedProxyAddThenCount":
        let proxy = WriteOnly().mutableOrderedSetValue(forKey: "ordered")
        proxy.add("a")
        _ = proxy.count
    case "write": NSObject().setValue("value", forKey: "missing")
    case "nil": Scalar().setValue(nil, forKey: "number")
    case "union": _ = NSSet().value(forKeyPath: "@unionOfSets.self")
    case "orderedSets": _ = NSOrderedSet(array: [NSSet()]).value(forKeyPath: "@unionOfSets.self")
    case "setObjects": _ = NSSet().value(forKeyPath: "@unionOfObjects.self")
    case "orderedObjects": _ = NSOrderedSet().value(forKeyPath: "@distinctUnionOfObjects.self")
    case "sumNaN", "sumPositiveInfinity", "sumNegativeInfinity", "sumOverflow", "averageOverflow":
        let value: Double
        switch argument {
        case "sumNaN": value = .nan
        case "sumPositiveInfinity": value = .infinity
        case "sumNegativeInfinity": value = -.infinity
        default: value = .greatestFiniteMagnitude
        }
        let array = NSArray(array: [NSNumber(value: value)])
        let path = argument == "averageOverflow" ? "@avg.self" : "@sum.self"
        _ = array.value(forKeyPath: path)
    case "averageUnderflow":
        _ = NSArray(array: [NSNumber(value: 1e-100)]).value(forKeyPath: "@avg.self")
    case "rangeString": Scalar().setValue("{3, 4}" as NSString, forKey: "range")
    case "uintString": Scalar().setValue("42", forKey: "uint")
    case "missingPath": _ = NSArray().value(forKeyPath: "@sum")
    case "unknown": _ = NSArray().value(forKeyPath: "@unknown.self")
    default: break
    }
    print("returned from \(argument)")
}

var checks = 0
func check(_ holds: Bool, _ message: String) {
    checks += 1
    if !holds { print("FAILED: \(message)") }
}

let scalar = Scalar()
scalar.setValue("42", forKey: "uint32")
check(scalar.uint32 == 42, "UInt32 setter stores the converted string")

// M4. Creation is lazy even when the receiver cannot answer a count.
let writeOnly = WriteOnly()
let unreadable = writeOnly.mutableArrayValue(forKey: "items")
check(writeOnly.keys.isEmpty, "creating a proxy needs neither a read nor a write")
let unreadableSet = writeOnly.mutableSetValue(forKey: "tags")
check(writeOnly.keys.isEmpty, "creating a set proxy leaves the setter untouched")
let unreadableOrdered = writeOnly.mutableOrderedSetValue(forKey: "ordered")
check(writeOnly.keys.isEmpty, "creating an ordered set proxy leaves the setter untouched")

// M0, M4. Readable relationships without setters reach the undefined-key setter.
let sink = WithGetters()
sink.mutableArrayValue(forKey: "items").add("a")
sink.mutableSetValue(forKey: "tags").add("b")
sink.mutableOrderedSetValue(forKey: "ordered").add("c")
check(sink.keys == ["items", "tags", "ordered"], "one undefined-key write per mutation")
check(sink.received.count == 3 && sink.received[0] as? [String] == ["original", "a"],
      "undefined-key setter receives the edited array")
check(sink.received.count == 3 && ((sink.received[1] as? NSSet)?.allObjects as? [String])?.sorted() == ["b", "original"],
      "undefined-key setter receives the edited set")
check(sink.received.count == 3 && (sink.received[2] as? NSOrderedSet)?.array as? [String] == ["original", "c"],
      "undefined-key setter receives the edited ordered set")

// M0. A setter takes precedence even when the stored collection is mutable.
let holder = WithSetter()
let original = holder.items
let proxy = holder.mutableArrayValue(forKey: "items")
proxy.add("a")
let first = holder.items
proxy.replaceObject(at: 0, with: "b")
check(holder.writes == 2 && original.count == 0 && first.count == 1 && first[0] as? String == "a"
      && holder.items.count == 1 && holder.items[0] as? String == "b", "setter receives successive copies")

// M0. An existing observer of the ivar sees the same collection change.
let owner = Relationships()
let items = NSMutableArray()
let tags = NSMutableSet()
let ordered = NSMutableOrderedSet()
owner.setValue(items, forKey: "items")
owner.setValue(tags, forKey: "tags")
owner.setValue(ordered, forKey: "ordered")
owner.mutableArrayValue(forKey: "items").add("a")
owner.mutableSetValue(forKey: "tags").add("b")
owner.mutableOrderedSetValue(forKey: "ordered").add("c")
check(owner.value(forKey: "items") as? NSMutableArray === items && items.count == 1
      && items[0] as? String == "a", "array ivar mutated in place")
check(owner.value(forKey: "tags") as? NSMutableSet === tags && tags.count == 1
      && tags.contains("b"), "set ivar mutated in place")
check(owner.value(forKey: "ordered") as? NSMutableOrderedSet === ordered && ordered.count == 1
      && ordered[0] as? String == "c", "ordered set ivar mutated in place")
let arrayProxy = owner.mutableArrayValue(forKey: "items")
arrayProxy.insert("first", at: 0)
arrayProxy.replaceObject(at: 0, with: "changed")
arrayProxy.removeLastObject()
check(items.count == 1 && items[0] as? String == "changed", "array edits reach the ivar")
owner.mutableSetValue(forKey: "tags").remove("b")
check(tags.count == 0, "set removal reaches the ivar")
let orderedProxy = owner.mutableOrderedSetValue(forKey: "ordered")
orderedProxy.insert("first", at: 0)
orderedProxy.replaceObject(at: 1, with: "changed")
orderedProxy.removeObject(at: 0)
check(ordered.count == 1 && ordered[0] as? String == "changed", "ordered edits reach the ivar")

// O15. The ordinary union preserves multiplicity across sets, even
// with an empty inner set. Set enumeration order is unspecified.
let groups = NSArray(array: [NSSet(array: ["left", "shared"]), NSSet(), NSSet(array: ["shared"])])
let joined = groups.value(forKeyPath: "@unionOfSets.self") as? NSArray
check(joined?.count == 3 && joined?.compactMap { $0 as? String }.sorted() == ["left", "shared", "shared"],
      "union of sets keeps repeated elements")
let empty = NSArray().value(forKeyPath: "@unionOfSets.self") as? NSArray
check(empty?.count == 0, "union of no sets returns an empty array")

// O11. The scalar bridge is a double, but the decimal result keeps all
// the digits of the sum, including a unit beyond double precision.
let large = 1 << 53
let numbers = NSArray(array: [NSNumber(value: large), NSNumber(value: 1)])
let sum = numbers.value(forKeyPath: "@sum.self") as? NSDecimalNumber
check(sum?.decimalValue == Decimal(large + 1) && sum?.description == String(large + 1),
      "sum keeps the decimal and its description")
check(sum.map { String(cString: $0.objCType) } == "d" && sum?.doubleValue == Double(large + 1),
      "sum bridges as a double")

print("checks:", checks)
