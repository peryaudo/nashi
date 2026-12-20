// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_Animation_customMirror(_ r: Recorder) {
    let reference: (Animation) -> Mirror = { $0.customMirror }
    _ = reference
    r.record("compiles", true)
}
