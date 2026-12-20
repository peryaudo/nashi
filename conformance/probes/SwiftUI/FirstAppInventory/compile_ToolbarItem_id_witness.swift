// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ToolbarItem_id_witness(_ r: Recorder) {
    let reference = { (item: ToolbarItem<String, Text>) -> String in item.id }
    _ = reference
    r.record("compiles", true)
}
