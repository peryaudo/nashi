// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private nonisolated func reference(_ value: ForEach<[Int], Int, Text>) -> ForEach<[Int], Int, Text>.Body {
    value.body
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_nonisolated_ForEach(_ r: Recorder) {
    let read: (ForEach<[Int], Int, Text>) -> ForEach<[Int], Int, Text>.Body = reference
    _ = read
    r.record("compiles", true)
}
