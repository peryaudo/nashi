// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_background(_ r: Recorder) {
    let reference = { (text: SwiftUI.Text) in text.background(SwiftUI.Color.red) }
    _ = reference
    r.record("compiles", true)
}
