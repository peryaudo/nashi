// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_Edge_Set_top(_ r: Recorder) {
    let reference = { SwiftUI.Edge.Set.top }
    _ = reference
    r.record("compiles", true)
}
