// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_VerticalAlignment_equal(_ r: Recorder) {
    let reference: (VerticalAlignment, VerticalAlignment) -> Bool = VerticalAlignment.==
    _ = reference
    r.record("compiles", true)
}
