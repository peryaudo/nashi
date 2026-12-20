// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private nonisolated func reference(_ value: Group<WindowGroup<Text>>) -> Group<WindowGroup<Text>>.Body {
    value.body
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_nonisolated_Group_Scene(_ r: Recorder) {
    let read: (Group<WindowGroup<Text>>) -> Group<WindowGroup<Text>>.Body = reference
    _ = read
    r.record("compiles", true)
}
