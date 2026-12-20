// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ToolbarItemPlacement_automatic(_ r: Recorder) {
    let reference = {
        let _: ToolbarItemPlacement = ToolbarItemPlacement.automatic
    }
    _ = reference
    r.record("compiles", true)
}
