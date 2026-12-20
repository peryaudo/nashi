// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryProperty: DynamicProperty { mutating func update() {} }

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_requirements_DynamicProperty(_ r: Recorder) {
    let compile = {
        let reference = {
            var value = InventoryProperty()
            value.update()
        }
        _ = reference
    }
    _ = compile
    r.record("compiles", true)
}
