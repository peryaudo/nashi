// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_State_wrappedValue(_ r: Recorder) {
    let reference = {
        let state = State(wrappedValue: 3)
        let _: Int = state.wrappedValue
        state.wrappedValue = 4
    }
    _ = reference
    r.record("compiles", true)
}
