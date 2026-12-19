// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_RoundedRectangle_init_cornerRadius(_ r: Recorder) {
    let reference = { SwiftUI.RoundedRectangle(cornerRadius: 2) }
    _ = reference
    r.record("compiles", true)
}
