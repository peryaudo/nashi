// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private nonisolated func reference(_ value: Section<Text, Text, Text>) -> Section<Text, Text, Text>.Body {
    value.body
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_nonisolated_Section(_ r: Recorder) {
    let read: (Section<Text, Text, Text>) -> Section<Text, Text, Text>.Body = reference
    _ = read
    r.record("compiles", true)
}
