// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private nonisolated func reference(_ value: WindowGroup<Text>) {
    _ = value.body
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_nonisolated_WindowGroup(_ r: Recorder) {
    let read: (WindowGroup<Text>) -> Void = reference
    _ = read
    r.record("compiles", true)
}
