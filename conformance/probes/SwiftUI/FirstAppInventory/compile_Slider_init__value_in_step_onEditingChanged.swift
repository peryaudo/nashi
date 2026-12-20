// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Slider_init__value_in_step_onEditingChanged(_ r: Recorder) {
    let reference = {
        let _: Slider<EmptyView, EmptyView> = Slider(value: Binding.constant(0.5), in: 0.0...1.0)
        let _: Slider<EmptyView, EmptyView> = Slider(value: Binding.constant(0.5), in: 0.0...1.0, step: 0.1, onEditingChanged: { _ in })
    }
    _ = reference
    r.record("compiles", true)
}
