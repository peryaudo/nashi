// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryToolbar: ToolbarContent { var body: ToolbarItem<Void, Text> { ToolbarItem { Text("Item") } } }

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_requirements_ToolbarContent(_ r: Recorder) {
    let compile = {
        func check<T: ToolbarContent>(_ type: T.Type) { _ = T.Body.self }
        check(InventoryToolbar.self)
    }
    _ = compile
    r.record("compiles", true)
}
