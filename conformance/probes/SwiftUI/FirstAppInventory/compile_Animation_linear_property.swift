// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Animation_linear_property(_ r: Recorder) {
    let reference = {
        let _: Animation = Animation.linear
    }
    _ = reference
    r.record("compiles", true)
}
