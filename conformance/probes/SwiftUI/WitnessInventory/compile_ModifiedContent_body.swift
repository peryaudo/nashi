// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryModifier: ViewModifier {
    func body(content: Content) -> some View { content }
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_ModifiedContent_body(_ r: Recorder) {
    func check<C: View, M: ViewModifier>(_ type: ModifiedContent<C, M>.Type) {
        let reference: @MainActor (ModifiedContent<C, M>) -> ModifiedContent<C, M>.Body = { $0.body }
        _ = reference
    }
    check(ModifiedContent<Text, InventoryModifier>.self)
    r.record("compiles", true)
}
