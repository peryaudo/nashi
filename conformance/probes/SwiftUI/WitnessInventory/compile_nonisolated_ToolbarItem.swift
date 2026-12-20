// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private nonisolated func reference(_ value: ToolbarItem<Void, Text>) -> ToolbarItem<Void, Text>.Body {
    value.body
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_nonisolated_ToolbarItem(_ r: Recorder) {
    let read: (ToolbarItem<Void, Text>) -> ToolbarItem<Void, Text>.Body = reference
    _ = read
    r.record("compiles", true)
}
