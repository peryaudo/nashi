// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_frame_width_height(_ r: Recorder) {
    let reference = { (text: SwiftUI.Text) in text.frame(width: 10, height: 20) }
    _ = reference
    r.record("compiles", true)
}
