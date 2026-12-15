// SPDX-License-Identifier: Apache-2.0

import Foundation

var checks = 0
func check(_ holds: Bool, _ what: String) {
    checks += 1
    if !holds { print("FAILED", what) }
}

func chain(_ object: AnyObject) -> [String] {
    var current: AnyClass? = type(of: object)
    var names: [String] = []
    while let cls = current {
        names.append(NSStringFromClass(cls))
        current = (cls as! NSObject.Type).superclass()
    }
    return names
}

// Borrow each block as an object so Swift can inspect its dynamic type
// without converting it to a closure.
func inspect(_ capturing: Bool) -> [String] {
    var chains: [[String]] = []
    var swiftCopies: [[String]] = []
    let same = FRInspectBlock(capturing) { cls, object in
        check(type(of: object) == cls, "Swift sees the original Objective-C class")
        let names = chain(object)
        check(NSClassFromString(names[0]) == cls, "block class lookup by name")
        check(names.dropFirst() == ["NSBlock", "NSObject"], "block superclass chain")

        // Only the original capturing literal must move to the heap (D6).
        let onStack = capturing && chains.isEmpty
        let copy = object.copy() as AnyObject
        check((copy === object) == !onStack, "Swift copy identity")
        check(type(of: object) == cls, "copy preserves the source class")
        chains.append(names)
        swiftCopies.append(chain(copy))
    }
    check(same == !capturing, "only the global literal is its own copy")
    check(chains.count == 2 && swiftCopies == [chains[1], chains[1]],
          "Swift copy and copy of copy match the Objective-C copy chain")
    return chains.map { $0[0] }
}

let global = inspect(false)
let local = inspect(true)
let block: @convention(block) () -> Void = {}
let object = unsafeBitCast(block, to: AnyObject.self)
check(global.count == 2 && global[0] == global[1], "copy preserves the global class")
check(Set(global + local).count == 3, "distinct global, stack and heap classes")
check(local.count == 2 && local[1] == NSStringFromClass(type(of: object)),
      "the copied capturing literal has the Swift block's class")
FRCheckBlockIMPs { holds, message in check(holds, String(cString: message)) }
print("checks:", checks)
