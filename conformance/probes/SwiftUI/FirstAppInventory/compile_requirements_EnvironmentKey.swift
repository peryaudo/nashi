// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryKey: EnvironmentKey { static let defaultValue = 3 }

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_requirements_EnvironmentKey(_ r: Recorder) {
    let compile = {
        func check<T: EnvironmentKey>(_ type: T.Type) { _ = T.Value.self; _ = T.defaultValue }
        let reference = { check(InventoryKey.self) }
        _ = reference
    }
    _ = compile
    r.record("compiles", true)
}
