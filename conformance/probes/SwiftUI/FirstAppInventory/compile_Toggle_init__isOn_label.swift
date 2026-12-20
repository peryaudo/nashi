// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Toggle_init__isOn_label(_ r: Recorder) {
    let reference = {
        let _: Toggle<Text> = Toggle(isOn: Binding.constant(true)) { Text("Toggle") }
    }
    _ = reference
    r.record("compiles", true)
}
