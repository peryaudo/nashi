// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryView: View { var body: Text { Text("View") } }

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_requirements_View(_ r: Recorder) {
    let compile = {
        func check<T: View>(_ type: T.Type) { _ = T.Body.self }
        check(InventoryView.self)
    }
    _ = compile
    r.record("compiles", true)
}
