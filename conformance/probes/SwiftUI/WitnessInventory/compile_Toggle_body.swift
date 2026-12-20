// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_Toggle_body(_ r: Recorder) {
    func check<L: View>(_ type: Toggle<L>.Type) {
        let reference: @MainActor (Toggle<L>) -> Void = { value in _ = value.body }
        _ = reference
    }
    check(Toggle<Text>.self)
    r.record("compiles", true)
}
