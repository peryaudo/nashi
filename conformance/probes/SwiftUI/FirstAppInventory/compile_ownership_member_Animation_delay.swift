// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_Animation_delay(_ r: Recorder) {
    let reference = { (animation: SwiftUI.Animation, duration: Double) -> SwiftUI.Animation in
        animation.delay(duration)
    }
    _ = reference
    r.record("compiles", true)
}
