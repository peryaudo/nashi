// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_EnvironmentValues_layoutDirection(_ r: Recorder) {
    let reference = { (values: SwiftUI.EnvironmentValues) -> SwiftUI.LayoutDirection in values.layoutDirection }
    _ = reference
    r.record("compiles", true)
}
