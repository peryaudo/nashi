// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ViewModifier_body_never(_ r: Recorder) {
    func reference<M: ViewModifier>(_ modifier: M, content: M.Content) -> Never where M.Body == Never {
        modifier.body(content: content)
    }
    r.record("compiles", true)
}
