// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_type_ToolbarItemPlacement(_ r: Recorder) {
    _ = ToolbarItemPlacement.self
    r.record("compiles", true)
}
