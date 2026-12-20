// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_SafeAreaRegions_equal(_ r: Recorder) {
    let reference: (SafeAreaRegions, SafeAreaRegions) -> Bool = SafeAreaRegions.==
    _ = reference
    r.record("compiles", true)
}
