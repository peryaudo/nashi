// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_EnvironmentValues_accessibilityEnabled(_ r: Recorder) {
    let reference = { (values: SwiftUI.EnvironmentValues) -> Bool in values.accessibilityEnabled }
    _ = reference
    r.record("compiles", true)
}
