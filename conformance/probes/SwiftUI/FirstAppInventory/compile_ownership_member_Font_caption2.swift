// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_Font_caption2(_ r: Recorder) {
    let reference = { SwiftUI.Font.caption2 }
    _ = reference
    r.record("compiles", true)
}
