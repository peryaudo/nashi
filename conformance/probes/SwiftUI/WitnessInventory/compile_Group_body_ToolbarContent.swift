// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_Group_body_ToolbarContent(_ r: Recorder) {
    func check<C: ToolbarContent>(_ type: Group<C>.Type) {
        let reference: @MainActor (Group<C>) -> Group<C>.Body = { $0.body }
        _ = reference
    }
    check(Group<ToolbarItem<Void, Text>>.self)
    r.record("compiles", true)
}
