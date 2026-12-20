// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Animation_default(_ r: Recorder) {
    let reference = {
        let _: Animation = Animation.default
    }
    _ = reference
    r.record("compiles", true)
}
