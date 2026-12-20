// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct FirstAppOwnershipPreferenceValue: SwiftUI.PreferenceKey {
    static let defaultValue: Int = 0

    static func reduce(value: inout Int, nextValue: () -> Int) {
        value = nextValue()
    }
}

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_preference(_ r: Recorder) {
    let reference = {
        SwiftUI.Color.clear.preference(key: FirstAppOwnershipPreferenceValue.self, value: 1)
    }
    _ = reference
    r.record("compiles", true)
}
