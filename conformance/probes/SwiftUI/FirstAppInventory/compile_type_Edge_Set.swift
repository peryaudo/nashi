// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_type_Edge_Set(_ r: Recorder) {
    _ = Edge.Set.self
    r.record("compiles", true)
}
