// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_Spacer_init_minLength(_ r: Recorder) {
    let reference = { SwiftUI.Spacer(minLength: 2) }
    _ = reference
    r.record("compiles", true)
}
