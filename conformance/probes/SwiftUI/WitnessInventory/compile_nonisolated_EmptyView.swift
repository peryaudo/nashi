// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private nonisolated func reference(_ value: EmptyView) -> EmptyView.Body {
    value.body
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_nonisolated_EmptyView(_ r: Recorder) {
    let read: (EmptyView) -> EmptyView.Body = reference
    _ = read
    r.record("compiles", true)
}
