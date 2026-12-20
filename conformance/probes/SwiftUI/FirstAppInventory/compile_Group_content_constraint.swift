// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Group_content_constraint(_ r: Recorder) {
    func reference<C: View>(_ value: C) -> Group<C> { Group { value } }
    let typed = { () -> Group<Text> in reference(Text("Group")) }
    _ = typed
    r.record("compiles", true)
}
