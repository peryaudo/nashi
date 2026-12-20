// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_Picker_body(_ r: Recorder) {
    func check<L: View, S: Hashable, C: View>(_ type: Picker<L, S, C>.Type) {
        let reference: @MainActor (Picker<L, S, C>) -> Void = { value in _ = value.body }
        _ = reference
    }
    check(Picker<Text, Int, Text>.self)
    r.record("compiles", true)
}
