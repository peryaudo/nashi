// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryHashable: Hashable { let id: Int }

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_NavigationPath_append_hashable(_ r: Recorder) {
    let reference = {
        var path = NavigationPath()
        path.append(InventoryHashable(id: 3))
    }
    _ = reference
    r.record("compiles", true)
}
