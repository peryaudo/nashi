// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_Animation_equal(_ r: Recorder) {
    let reference: (Animation, Animation) -> Bool = Animation.==
    _ = reference
    r.record("compiles", true)
}
