// SPDX-License-Identifier: Apache-2.0

import Foundation

var checks = 0
func check(_ holds: Bool, _ what: String) {
    checks += 1
    if !holds { print("FAILED", what) }
}

// Borrow each block as an object so Swift can inspect its dynamic type
// without converting it to a closure.
func inspect(_ capturing: Bool) -> [String] {
    var names: [String] = []
    let same = FRInspectBlock(capturing) { cls, object in
        check(type(of: object) == cls, "Swift sees the original Objective-C class")
        let name = NSStringFromClass(type(of: object))
        check(NSClassFromString(name) == cls, "block class lookup by name")
        names.append(name)
        var ancestors: [String] = []
        var current = type(of: object)
        while let parent = current.superclass() {
            ancestors.append(NSStringFromClass(parent))
            current = parent as! NSObject.Type
        }
        check(ancestors == ["NSBlock", "NSObject"], "block superclass chain")
    }
    check(same == !capturing, "only the global literal is its own copy")
    return names
}

let global = inspect(false)
let local = inspect(true)
let block: @convention(block) () -> Void = {}
let object = unsafeBitCast(block, to: AnyObject.self)
check(global.count == 2 && global[0] == global[1], "copy preserves the global class")
check(Set(global + local).count == 3, "distinct global, stack and heap classes")
check(local.count == 2 && local[1] == NSStringFromClass(type(of: object)),
      "the copied capturing literal has the Swift block's class")
print("checks:", checks)
