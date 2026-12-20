// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_Edge_Set_bottom(_ r: Recorder) {
    let reference = { SwiftUI.Edge.Set.bottom }
    _ = reference
    r.record("compiles", true)
}
