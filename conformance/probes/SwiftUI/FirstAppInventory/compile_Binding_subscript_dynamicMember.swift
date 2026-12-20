// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryValue { var number: Int }

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Binding_subscript_dynamicMember(_ r: Recorder) {
    let reference = {
        let value = Binding.constant(InventoryValue(number: 3))
        let _: Binding<Int> = value[dynamicMember: \InventoryValue.number]
    }
    _ = reference
    r.record("compiles", true)
}
