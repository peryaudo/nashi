// SPDX-License-Identifier: Apache-2.0
import Foundation

struct Item {
    var count: Int
    var name: String
    var tags: [String]?
}

let comparison = #Predicate<Item> { $0.count >= 2 && $0.count < 5 }
let empty = #Predicate<Item> { $0.name.isEmpty }
let tag = "swift"
let contains = #Predicate<Item> { $0.tags?.contains(tag) ?? false }
let localized = #Predicate<Item> { $0.name.localizedStandardContains("cafe") }
func capturedContains(_ captured: [String]?) -> Predicate<Item> {
    #Predicate<Item> { item in captured?.contains(item.name) == true }
}
let conditional = #Predicate<Item> {
    if $0.count > 0 {
        $0.tags?.contains(tag) ?? false
    } else {
        $0.name.isEmpty
    }
}

let first = Item(count: 2, name: "Café", tags: ["swift"])
let second = Item(count: 0, name: "", tags: nil)
let third = Item(count: 5, name: "Tea", tags: [])
var checks = 0
func check(_ value: Bool, _ expected: Bool) {
    precondition(value == expected)
    checks += 1
}
check(try comparison.evaluate(first), true)
check(try comparison.evaluate(second), false)
check(try comparison.evaluate(third), false)
check(try empty.evaluate(first), false)
check(try empty.evaluate(second), true)
check(try contains.evaluate(first), true)
check(try contains.evaluate(second), false)
check(try contains.evaluate(third), false)
check(try localized.evaluate(first), true)
check(try localized.evaluate(third), false)
check(try conditional.evaluate(first), true)
check(try conditional.evaluate(second), true)
check(try conditional.evaluate(third), false)
check(try capturedContains(nil).evaluate(first), false)
check(try capturedContains([]).evaluate(first), false)
check(try capturedContains(["Tea", "Café"]).evaluate(first), true)
check(try capturedContains(["Tea", "café"]).evaluate(first), false)
print("checks: \(checks)")
