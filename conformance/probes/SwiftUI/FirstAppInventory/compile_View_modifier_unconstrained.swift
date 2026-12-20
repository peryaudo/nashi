// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_View_modifier_unconstrained(_ r: Recorder) {
    func reference<V: View, T>(_ view: V, _ value: T) -> ModifiedContent<V, T> {
        view.modifier(value)
    }
    r.record("compiles", true)
}
