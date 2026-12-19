// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit
import Combine

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_onReceive(_ r: Recorder) {
    let reference = { (text: SwiftUI.Text) in text.onReceive(Combine.Just(1)) { _ in } }
    _ = reference
    r.record("compiles", true)
}
