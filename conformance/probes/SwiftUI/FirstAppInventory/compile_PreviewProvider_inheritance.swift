// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryInheritedPreview: PreviewProvider {
    static var previews: Text { Text("Preview") }
}

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_PreviewProvider_inheritance(_ r: Recorder) {
    func requiresBase<T: _PreviewProvider>(_ type: T.Type) {}
    requiresBase(InventoryInheritedPreview.self)
    r.record("compiles", true)
}
