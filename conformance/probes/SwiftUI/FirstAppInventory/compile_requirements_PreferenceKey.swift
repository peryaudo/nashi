// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryKey: PreferenceKey {
    static let defaultValue = 0
    static func reduce(value: inout Int, nextValue: () -> Int) { value += nextValue() }
}

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_requirements_PreferenceKey(_ r: Recorder) {
    let compile = {
        func check<T: PreferenceKey>(_ type: T.Type) { _ = T.Value.self }
        check(InventoryKey.self)
    }
    _ = compile
    r.record("compiles", true)
}
