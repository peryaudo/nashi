// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_SafeAreaRegions_raw_witness(_ r: Recorder) {
    let reference = { (regions: SafeAreaRegions) -> SafeAreaRegions in SafeAreaRegions(rawValue: regions.rawValue) }
    _ = reference
    r.record("rawType", String(describing: SafeAreaRegions.RawValue.self))
}
