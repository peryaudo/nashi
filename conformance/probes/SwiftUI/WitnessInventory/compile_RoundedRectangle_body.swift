// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_RoundedRectangle_body(_ r: Recorder) {
    let reference: @MainActor (RoundedRectangle) -> RoundedRectangle.Body = { $0.body }
    _ = reference
    r.record("compiles", true)
}
