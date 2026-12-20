// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_Slider_body(_ r: Recorder) {
    func check<L: View, V: View>(_ type: Slider<L, V>.Type) {
        let reference: @MainActor (Slider<L, V>) -> Void = { value in _ = value.body }
        _ = reference
    }
    check(Slider<Text, Text>.self)
    r.record("compiles", true)
}
