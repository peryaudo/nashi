// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_padding_edges(_ r: Recorder) {
    let reference = { (text: SwiftUI.Text) in text.padding(.horizontal) }
    _ = reference
    r.record("compiles", true)
}
