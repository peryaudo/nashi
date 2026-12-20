// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_EnvironmentValues_sizeCategory(_ r: Recorder) {
    let reference = { (values: SwiftUI.EnvironmentValues) -> SwiftUI.ContentSizeCategory in values.sizeCategory }
    _ = reference
    r.record("compiles", true)
}
