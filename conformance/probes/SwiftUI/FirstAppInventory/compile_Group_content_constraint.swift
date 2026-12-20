// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Group_content_constraint(_ r: Recorder) {
    func reference<C>(_ value: C) -> Group<C> { Group { value } }
    let typed = { () -> Group<Int> in reference(7) }
    _ = typed
    r.record("compiles", true)
}
