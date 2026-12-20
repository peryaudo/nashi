// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ToolbarContentBuilder_buildExpression(_ r: Recorder) {
    let reference = {
        let _: ToolbarItem<Void, Text> = ToolbarContentBuilder.buildExpression(ToolbarItem { Text("Item") })
    }
    _ = reference
    r.record("compiles", true)
}
