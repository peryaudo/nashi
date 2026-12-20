// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_State_init__wrappedValue(_ r: Recorder) {
    let reference = {
        let _: State<Int> = State(wrappedValue: 3)
    }
    _ = reference
    r.record("compiles", true)
}
