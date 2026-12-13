// SPDX-License-Identifier: Apache-2.0

import Foundation

var checks = 0
func check(_ holds: Bool, _ what: String) {
    checks += 1
    if !holds { print("FAILED", what) }
}

// Only the class crosses into Swift. Converting a literal to a Swift closure
// could copy it before its first class lookup.
func inspect(_ capturing: Bool) -> [String] {
    var names: [String] = []
    let same = FRInspectBlock(capturing) { cls in
        let name = NSStringFromClass(cls)
        check(NSClassFromString(name) == cls, "block class lookup by name")
        names.append(name)
        var ancestors: [String] = []
        var current = cls as! NSObject.Type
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
