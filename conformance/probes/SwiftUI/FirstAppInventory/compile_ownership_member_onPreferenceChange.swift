// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct FirstAppOwnershipPreference: SwiftUI.PreferenceKey {
    static let defaultValue: Int = 0

    static func reduce(value: inout Int, nextValue: () -> Int) {
        value = nextValue()
    }
}

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_onPreferenceChange(_ r: Recorder) {
    let reference = { (text: SwiftUI.Text) in
        text.onPreferenceChange(FirstAppOwnershipPreference.self) { _ in }
    }
    _ = reference
    r.record("compiles", true)
}
