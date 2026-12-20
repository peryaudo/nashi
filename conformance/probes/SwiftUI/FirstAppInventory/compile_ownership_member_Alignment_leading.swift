// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_Alignment_leading(_ r: Recorder) {
    let reference = { SwiftUI.Alignment.leading }
    _ = reference
    r.record("compiles", true)
}
