// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_StrokeStyle_equal(_ r: Recorder) {
    let reference: (StrokeStyle, StrokeStyle) -> Bool = StrokeStyle.==
    _ = reference
    r.record("compiles", true)
}
