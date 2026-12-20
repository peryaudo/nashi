// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_LayoutDirection_rightToLeft(_ r: Recorder) {
    let reference = { SwiftUI.LayoutDirection.rightToLeft }
    _ = reference
    r.record("compiles", true)
}
