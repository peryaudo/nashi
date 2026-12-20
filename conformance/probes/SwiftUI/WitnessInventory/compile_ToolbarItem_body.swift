// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_ToolbarItem_body(_ r: Recorder) {
    func check<I, C: View>(_ type: ToolbarItem<I, C>.Type) {
        let reference: @MainActor (ToolbarItem<I, C>) -> ToolbarItem<I, C>.Body = { $0.body }
        _ = reference
    }
    check(ToolbarItem<Void, Text>.self)
    r.record("compiles", true)
}
