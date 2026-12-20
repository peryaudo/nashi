// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ToolbarContentBuilder_buildBlock(_ r: Recorder) {
    let reference = {
        func require<T: ToolbarContent>(_ value: T) {}
        require(ToolbarContentBuilder.buildBlock(ToolbarItem { Text("Item") }))
    }
    _ = reference
    r.record("compiles", true)
}
