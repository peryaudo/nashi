// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Edge_raw_witness(_ r: Recorder) {
    let reference = { (edge: Edge) -> Edge? in Edge(rawValue: edge.rawValue) }
    _ = reference
    r.record("rawType", String(describing: Edge.RawValue.self))
}
