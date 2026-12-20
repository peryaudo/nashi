// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Edge_Set_raw_witness(_ r: Recorder) {
    let reference = { (edges: Edge.Set) -> Edge.Set in Edge.Set(rawValue: edges.rawValue) }
    _ = reference
    r.record("rawType", String(describing: Edge.Set.RawValue.self))
}
