// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryModifier: ViewModifier {
    func body(content: Content) -> some View { content }
}

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_ModifiedContent(_ r: Recorder) {
    let compile = {
        func require0<T: View>(_ type: T.Type) {}
        require0(ModifiedContent<Text, InventoryModifier>.self)
    }
    _ = compile
    r.record("compiles", true)
}
