// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_FillStyle_equal(_ r: Recorder) {
    let reference: (FillStyle, FillStyle) -> Bool = FillStyle.==
    _ = reference
    r.record("compiles", true)
}
