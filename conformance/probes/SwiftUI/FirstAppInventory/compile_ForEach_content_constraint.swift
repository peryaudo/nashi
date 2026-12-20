// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ForEach_content_constraint(_ r: Recorder) {
    func reference<C>(_ value: C) -> ForEach<[Int], Int, C> {
        ForEach([1], id: \.self) { value }
    }
    let typed = { () -> ForEach<[Int], Int, Int> in reference(7) }
    _ = typed
    r.record("compiles", true)
}
