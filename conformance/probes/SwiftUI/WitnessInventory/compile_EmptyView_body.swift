// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_EmptyView_body(_ r: Recorder) {
    let reference: @MainActor (EmptyView) -> EmptyView.Body = { $0.body }
    _ = reference
    r.record("compiles", true)
}
