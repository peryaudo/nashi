// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_Edge_Set_equal(_ r: Recorder) {
    let reference: (Edge.Set, Edge.Set) -> Bool = { $0 == $1 }
    _ = reference
    r.record("compiles", true)
}
