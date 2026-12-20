// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryKey: EnvironmentKey { static let defaultValue = 3 }

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_EnvironmentValues_subscript(_ r: Recorder) {
    let reference = {
        var values = EnvironmentValues()
        let _: Int = values[InventoryKey.self]
        values[InventoryKey.self] = 4
    }
    _ = reference
    r.record("compiles", true)
}
