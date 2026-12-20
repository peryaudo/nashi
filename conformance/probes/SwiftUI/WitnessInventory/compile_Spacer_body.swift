// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_Spacer_body(_ r: Recorder) {
    let reference: @MainActor (Spacer) -> Spacer.Body = { $0.body }
    _ = reference
    r.record("compiles", true)
}
