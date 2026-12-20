// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Color_red(_ r: Recorder) {
    let reference = {
        let _: Color = Color.red
    }
    _ = reference
    r.record("compiles", true)
}
