// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_type_ToolbarContent(_ r: Recorder) {
    func require<T: ToolbarContent>(_ type: T.Type) {}
    let _: (any ToolbarContent).Type = (any ToolbarContent).self
    r.record("compiles", true)
}
