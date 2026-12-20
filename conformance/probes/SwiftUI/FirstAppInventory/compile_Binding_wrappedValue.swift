// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Binding_wrappedValue(_ r: Recorder) {
    let reference = {
        let value = Binding.constant(3)
        let _: Int = value.wrappedValue
        value.wrappedValue = 4
    }
    _ = reference
    r.record("compiles", true)
}
