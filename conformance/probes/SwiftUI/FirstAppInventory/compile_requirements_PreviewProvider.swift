// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryPreview: PreviewProvider { static var previews: Text { Text("Preview") } }

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_requirements_PreviewProvider(_ r: Recorder) {
    let compile = {
        func check<T: PreviewProvider>(_ type: T.Type) { _ = T.Previews.self }
        check(InventoryPreview.self)
    }
    _ = compile
    r.record("compiles", true)
}
