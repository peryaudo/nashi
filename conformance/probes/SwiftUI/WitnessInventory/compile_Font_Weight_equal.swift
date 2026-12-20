// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_Font_Weight_equal(_ r: Recorder) {
    let reference: (Font.Weight, Font.Weight) -> Bool = Font.Weight.==
    _ = reference
    r.record("compiles", true)
}
