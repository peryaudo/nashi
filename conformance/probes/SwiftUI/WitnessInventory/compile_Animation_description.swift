// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_Animation_description(_ r: Recorder) {
    let reference: (Animation) -> String = { $0.description }
    _ = reference
    r.record("compiles", true)
}
