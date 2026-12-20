// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private nonisolated func reference(_ value: Group<ToolbarItem<Void, Text>>) {
    _ = value.body
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_nonisolated_Group_ToolbarContent(_ r: Recorder) {
    let read: (Group<ToolbarItem<Void, Text>>) -> Void = reference
    _ = read
    r.record("compiles", true)
}
