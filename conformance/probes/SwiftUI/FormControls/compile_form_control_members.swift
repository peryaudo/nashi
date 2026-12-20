// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FormControls_compile_form_control_members(_ r: Recorder) {
    let reference = {
        let value = Binding<Double>.constant(0.5)
        _ = Slider(value: value)
        _ = Slider(value: value, in: 0...2)
        _ = Slider(value: value, in: 0...2, onEditingChanged: { _ in })
        _ = Slider(value: value, in: 0...2, step: 0.25)
        _ = Text("A").tag(1)
        _ = Text("A").tag(1, includeOptional: false)
        _ = Picker("Choice", selection: .constant(1)) { Text("A").tag(1) }
            .pickerStyle(.segmented)
        _ = Toggle(isOn: .constant(true)) { Text("On") }
        _ = Divider()
        _ = ProgressView().progressViewStyle(CircularProgressViewStyle())
    }
    _ = reference
    r.record("compiles", true)
}
