// SPDX-License-Identifier: Apache-2.0
import Foundation

final class WriteOnly: NSObject {
    var keys: [String] = []

    override func setValue(_ value: Any?, forUndefinedKey key: String) {
        keys.append(key)
    }
}

final class Scalar: NSObject {
    @objc var number = 1
}

if let argument = CommandLine.arguments.dropFirst().first {
    switch argument {
    case "read": _ = NSObject().value(forKey: "missing")
    case "write": NSObject().setValue("value", forKey: "missing")
    case "nil": Scalar().setValue(nil, forKey: "number")
    case "union": _ = NSSet().value(forKeyPath: "@unionOfSets.self")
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

// M0. No read of a missing key may prevent the undefined-key setter.
let sink = WriteOnly()
sink.mutableArrayValue(forKey: "items").add("a")
sink.mutableSetValue(forKey: "tags").add("b")
sink.mutableOrderedSetValue(forKey: "ordered").add("c")
check(sink.keys == ["items", "tags", "ordered"], "one undefined-key write per mutation")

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

print("checks:", checks)
