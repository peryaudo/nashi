// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_HorizontalAlignment_equal(_ r: Recorder) {
    let reference: (HorizontalAlignment, HorizontalAlignment) -> Bool = HorizontalAlignment.==
    _ = reference
    r.record("compiles", true)
}
