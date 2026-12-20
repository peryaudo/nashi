// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private nonisolated func reference(_ value: ForEach<[Int], Int, Text>) {
    _ = value.body
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_nonisolated_ForEach(_ r: Recorder) {
    let read: (ForEach<[Int], Int, Text>) -> Void = reference
    _ = read
    r.record("compiles", true)
}
