// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_Group_body_ToolbarContent(_ r: Recorder) {
    func check<C: ToolbarContent>(_ type: Group<C>.Type) {
        let reference: @MainActor (Group<C>) -> Void = { value in
            @MainActor
            func read<V: ToolbarContent>(_ view: V) { _ = view.body }
            read(value)
        }
        _ = reference
    }
    check(Group<ToolbarItem<Void, Text>>.self)
    r.record("compiles", true)
}
