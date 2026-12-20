// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_Animation_linear_duration_typed(_ r: Recorder) {
    let reference = { () -> SwiftUI.Animation in SwiftUI.Animation.linear(duration: 0.01) }
    _ = reference
    r.record("compiles", true)
}
