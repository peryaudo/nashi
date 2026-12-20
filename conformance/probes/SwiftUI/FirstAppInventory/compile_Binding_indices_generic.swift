// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Binding_indices_generic(_ r: Recorder) {
    func reference<V: MutableCollection>(_ binding: Binding<V>) -> V.Indices {
        binding.indices
    }
    let typed = { (binding: Binding<[Int]>) -> Range<Int> in reference(binding) }
    _ = typed
    r.record("compiles", true)
}
