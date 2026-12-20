// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryModifier: ViewModifier {
    func body(content: Content) -> some View { content }
}

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_type_ModifiedContent(_ r: Recorder) {
    _ = ModifiedContent<Text, InventoryModifier>.self
    r.record("compiles", true)
}
