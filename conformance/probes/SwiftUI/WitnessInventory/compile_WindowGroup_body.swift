// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_WindowGroup_body(_ r: Recorder) {
    func check<C: View>(_ type: WindowGroup<C>.Type) {
        let reference: @MainActor (WindowGroup<C>) -> Void = { value in _ = value.body }
        _ = reference
    }
    check(WindowGroup<Text>.self)
    r.record("compiles", true)
}
