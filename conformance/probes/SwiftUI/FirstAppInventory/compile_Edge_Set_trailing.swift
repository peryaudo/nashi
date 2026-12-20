// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Edge_Set_trailing(_ r: Recorder) {
    let reference = {
        let _: Edge.Set = Edge.Set.trailing
    }
    _ = reference
    r.record("compiles", true)
}
