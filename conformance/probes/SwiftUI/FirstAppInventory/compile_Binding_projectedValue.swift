// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Binding_projectedValue(_ r: Recorder) {
    let reference = {
        let value = Binding.constant(3)
        let _: Binding<Int> = value.projectedValue
    }
    _ = reference
    r.record("compiles", true)
}
