// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Binding_constant(_ r: Recorder) {
    let reference = {
        let _: Binding<Int> = Binding.constant(3)
    }
    _ = reference
    r.record("compiles", true)
}
