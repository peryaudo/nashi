// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_FillStyle_init__eoFill_antialiased(_ r: Recorder) {
    let reference = {
        let _: FillStyle = FillStyle()
        let _: FillStyle = FillStyle(eoFill: true, antialiased: false)
    }
    _ = reference
    r.record("compiles", true)
}
