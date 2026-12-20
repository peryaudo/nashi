// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryHashable: Hashable { let id: Int }

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_NavigationLink_init_value_hashable(_ r: Recorder) {
    let reference = {
        let _: NavigationLink<Text, Never> = NavigationLink(value: InventoryHashable(id: 3)) { Text("Link") }
    }
    _ = reference
    r.record("compiles", true)
}
