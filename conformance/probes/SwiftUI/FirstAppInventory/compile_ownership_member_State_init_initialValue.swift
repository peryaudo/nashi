// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_State_init_initialValue(_ r: Recorder) {
    let reference = { SwiftUI.State<Int>(initialValue: 1) }
    _ = reference
    r.record("compiles", true)
}
