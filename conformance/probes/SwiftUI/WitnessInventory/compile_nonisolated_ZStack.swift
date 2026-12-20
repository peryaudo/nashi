// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private nonisolated func reference(_ value: ZStack<Text>) -> ZStack<Text>.Body {
    value.body
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_nonisolated_ZStack(_ r: Recorder) {
    let read: (ZStack<Text>) -> ZStack<Text>.Body = reference
    _ = read
    r.record("compiles", true)
}
