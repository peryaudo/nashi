// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_multilineTextAlignment(_ r: Recorder) {
    let reference = { (text: SwiftUI.Text) in text.multilineTextAlignment(.center) }
    _ = reference
    r.record("compiles", true)
}
