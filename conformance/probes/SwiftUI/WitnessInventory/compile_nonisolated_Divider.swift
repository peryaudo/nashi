// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private nonisolated func reference(_ value: Divider) -> Divider.Body {
    value.body
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_nonisolated_Divider(_ r: Recorder) {
    let read: (Divider) -> Divider.Body = reference
    _ = read
    r.record("compiles", true)
}
