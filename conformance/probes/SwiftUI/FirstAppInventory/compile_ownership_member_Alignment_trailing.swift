// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_Alignment_trailing(_ r: Recorder) {
    let reference = { SwiftUI.Alignment.trailing }
    _ = reference
    r.record("compiles", true)
}
