// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private nonisolated func reference(_ value: Group<ToolbarItem<Void, Text>>) -> Group<ToolbarItem<Void, Text>>.Body {
    value.body
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_nonisolated_Group_ToolbarContent(_ r: Recorder) {
    let read: (Group<ToolbarItem<Void, Text>>) -> Group<ToolbarItem<Void, Text>>.Body = reference
    _ = read
    r.record("compiles", true)
}
