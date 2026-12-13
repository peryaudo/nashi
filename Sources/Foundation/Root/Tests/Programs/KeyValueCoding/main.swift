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

// O11. The scalar bridge is a double, but the decimal result keeps all
// the digits of the sum, including a unit beyond double precision.
let large = 1 << 53
let numbers = NSArray(array: [NSNumber(value: large), NSNumber(value: 1)])
let sum = numbers.value(forKeyPath: "@sum.self") as? NSDecimalNumber
check(sum?.decimalValue == Decimal(large + 1) && sum?.description == String(large + 1),
      "sum keeps the decimal and its description")
check(sum.map { String(cString: $0.objCType) } == "d" && sum?.doubleValue == Double(large + 1),
      "sum bridges as a double")

for value in [Double.nan, Double.infinity, -Double.infinity,
              Double.greatestFiniteMagnitude, Double.leastNonzeroMagnitude] {
    let array = NSArray(array: [NSNumber(value: value)])
    let result = array.value(forKeyPath: "@sum.self") as? NSDecimalNumber
    check(result?.decimalValue.isNaN == true && result?.doubleValue.isNaN == true,
          "sum outside decimal range: \(value)")
}

print("checks:", checks)
