// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_Group_body_Scene(_ r: Recorder) {
    func check<C: Scene>(_ type: Group<C>.Type) {
        let reference: @MainActor (Group<C>) -> Void = { value in _ = value.body }
        _ = reference
    }
    check(Group<WindowGroup<Text>>.self)
    r.record("compiles", true)
}
