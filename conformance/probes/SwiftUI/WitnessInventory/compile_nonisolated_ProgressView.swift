// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private nonisolated func reference(_ value: ProgressView<Text, Text>) -> ProgressView<Text, Text>.Body {
    value.body
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_nonisolated_ProgressView(_ r: Recorder) {
    let read: (ProgressView<Text, Text>) -> ProgressView<Text, Text>.Body = reference
    _ = read
    r.record("compiles", true)
}
