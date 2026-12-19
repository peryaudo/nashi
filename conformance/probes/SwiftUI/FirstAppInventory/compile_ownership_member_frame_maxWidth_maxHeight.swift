// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_frame_maxWidth_maxHeight(_ r: Recorder) {
    let reference = { (text: SwiftUI.Text) in text.frame(maxWidth: 10, maxHeight: 20, alignment: .center) }
    _ = reference
    r.record("compiles", true)
}
