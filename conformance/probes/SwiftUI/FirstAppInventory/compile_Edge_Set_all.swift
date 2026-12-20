// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Edge_Set_all(_ r: Recorder) {
    let reference = {
        let _: Edge.Set = Edge.Set.all
    }
    _ = reference
    r.record("compiles", true)
}
