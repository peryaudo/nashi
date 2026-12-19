// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_type_PreferenceKey(_ r: Recorder) {
    let _: (any SwiftUI.PreferenceKey).Type = (any SwiftUI.PreferenceKey).self
    r.record("compiles", true)
}
