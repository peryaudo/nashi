// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_LocalizedStringKey_equal(_ r: Recorder) {
    let reference: (LocalizedStringKey, LocalizedStringKey) -> Bool = LocalizedStringKey.==
    _ = reference
    r.record("compiles", true)
}
