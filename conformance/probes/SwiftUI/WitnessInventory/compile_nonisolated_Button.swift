// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private nonisolated func reference(_ value: Button<Text>) -> Button<Text>.Body {
    value.body
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_nonisolated_Button(_ r: Recorder) {
    let read: (Button<Text>) -> Button<Text>.Body = reference
    _ = read
    r.record("compiles", true)
}
