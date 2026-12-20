// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_EnvironmentValues_layoutDirection_set(_ r: Recorder) {
    let reference = { (values: inout SwiftUI.EnvironmentValues, value: SwiftUI.LayoutDirection) in
        values.layoutDirection = value
    }
    _ = reference
    r.record("compiles", true)
}
