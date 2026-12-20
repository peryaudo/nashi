// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Binding_formIndex_after(_ r: Recorder) {
    func reference<V: MutableCollection>(_ binding: Binding<V>, index: inout V.Index) {
        binding.formIndex(after: &index)
    }
    let typed = { (binding: Binding<[Int]>, index: inout Int) in
        reference(binding, index: &index)
    }
    _ = typed
    r.record("compiles", true)
}
