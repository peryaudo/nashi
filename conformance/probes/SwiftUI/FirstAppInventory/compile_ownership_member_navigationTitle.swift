// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_navigationTitle(_ r: Recorder) {
    let reference = { (text: SwiftUI.Text) in text.navigationTitle("Title") }
    _ = reference
    r.record("compiles", true)
}
