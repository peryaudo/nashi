// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Alignment_center(_ r: Recorder) {
    let reference = {
        let _: Alignment = Alignment.center
    }
    _ = reference
    r.record("compiles", true)
}
