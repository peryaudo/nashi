// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ForEach_content_constraint(_ r: Recorder) {
    func reference<C: View>(_ value: C) -> ForEach<[Int], Int, C> {
        ForEach([1], id: \.self) { _ in value }
    }
    let typed = { () -> ForEach<[Int], Int, Text> in reference(Text("Row")) }
    _ = typed
    r.record("compiles", true)
}
