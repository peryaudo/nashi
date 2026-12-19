// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_Animation_easeInOut_duration(_ r: Recorder) {
    let reference = { SwiftUI.Animation.easeInOut(duration: 0.2) }
    _ = reference
    r.record("compiles", true)
}
