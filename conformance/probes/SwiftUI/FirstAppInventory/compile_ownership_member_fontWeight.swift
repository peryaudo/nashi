// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_fontWeight(_ r: Recorder) {
    let reference = { (text: SwiftUI.Text) in text.fontWeight(.light) }
    _ = reference
    r.record("compiles", true)
}
