// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private nonisolated func reference(_ value: HStack<Text>) -> HStack<Text>.Body {
    value.body
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_nonisolated_HStack(_ r: Recorder) {
    let read: (HStack<Text>) -> HStack<Text>.Body = reference
    _ = read
    r.record("compiles", true)
}
