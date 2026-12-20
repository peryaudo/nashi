// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryBindingID: Identifiable { let id: String }

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Binding_id_witness(_ r: Recorder) {
    func reference<V: Identifiable>(_ binding: Binding<V>) -> V.ID { binding.id }
    let typed = { (binding: Binding<InventoryBindingID>) -> String in reference(binding) }
    _ = typed
    r.record("compiles", true)
}
