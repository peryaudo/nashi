// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private nonisolated func reference(_ value: VStack<Text>) -> VStack<Text>.Body {
    value.body
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_nonisolated_VStack(_ r: Recorder) {
    let read: (VStack<Text>) -> VStack<Text>.Body = reference
    _ = read
    r.record("compiles", true)
}
