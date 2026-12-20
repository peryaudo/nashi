// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryModifier: ViewModifier {
    func body(content: Content) -> some View { content }
}

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_requirements_ViewModifier(_ r: Recorder) {
    let compile = {
        func check<T: ViewModifier>(_ type: T.Type) { _ = T.Body.self; _ = T.Content.self }
        check(InventoryModifier.self)
    }
    _ = compile
    r.record("compiles", true)
}
