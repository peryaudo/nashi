// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private nonisolated func reference(_ value: Color) -> Color.Body {
    value.body
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_nonisolated_Color(_ r: Recorder) {
    let read: (Color) -> Color.Body = reference
    _ = read
    r.record("compiles", true)
}
