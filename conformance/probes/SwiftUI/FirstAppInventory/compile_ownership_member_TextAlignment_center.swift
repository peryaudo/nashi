// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_TextAlignment_center(_ r: Recorder) {
    let reference = { SwiftUI.TextAlignment.center }
    _ = reference
    r.record("compiles", true)
}
