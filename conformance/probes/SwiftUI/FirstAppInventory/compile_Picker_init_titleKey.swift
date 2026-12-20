// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Picker_init_titleKey(_ r: Recorder) {
    let reference = {
        let _: Picker<Text, Int, Text> = Picker(LocalizedStringKey("Picker"), selection: Binding.constant(1)) { Text("One") }
    }
    _ = reference
    r.record("compiles", true)
}
