// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryModifier: ViewModifier {
    func body(content: Content) -> some View { content }
}

private nonisolated func reference(_ value: ModifiedContent<Text, InventoryModifier>) -> ModifiedContent<Text, InventoryModifier>.Body {
    value.body
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_nonisolated_ModifiedContent(_ r: Recorder) {
    let read: (ModifiedContent<Text, InventoryModifier>) -> ModifiedContent<Text, InventoryModifier>.Body = reference
    _ = read
    r.record("compiles", true)
}
