// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_Button_body(_ r: Recorder) {
    func check<L: View>(_ type: Button<L>.Type) {
        let reference: @MainActor (Button<L>) -> Void = { value in _ = value.body }
        _ = reference
    }
    check(Button<Text>.self)
    r.record("compiles", true)
}
