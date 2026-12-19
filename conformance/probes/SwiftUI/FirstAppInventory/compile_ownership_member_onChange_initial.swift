// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_onChange_initial(_ r: Recorder) {
    let reference = { (text: SwiftUI.Text) in text.onChange(of: 1, initial: true) { _, _ in } }
    _ = reference
    r.record("compiles", true)
}
