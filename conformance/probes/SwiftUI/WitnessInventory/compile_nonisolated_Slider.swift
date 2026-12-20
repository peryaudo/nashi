// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private nonisolated func reference(_ value: Slider<Text, Text>) -> Slider<Text, Text>.Body {
    value.body
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_nonisolated_Slider(_ r: Recorder) {
    let read: (Slider<Text, Text>) -> Slider<Text, Text>.Body = reference
    _ = read
    r.record("compiles", true)
}
