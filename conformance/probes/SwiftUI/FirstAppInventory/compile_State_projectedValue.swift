// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_State_projectedValue(_ r: Recorder) {
    let reference = {
        let state = State(wrappedValue: 3)
        let _: Binding<Int> = state.projectedValue
    }
    _ = reference
    r.record("compiles", true)
}
