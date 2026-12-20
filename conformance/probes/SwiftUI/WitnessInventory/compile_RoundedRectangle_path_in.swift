// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_RoundedRectangle_path_in(_ r: Recorder) {
    let reference: (RoundedRectangle, CGRect) -> Path = { $0.path(in: $1) }
    _ = reference
    r.record("compiles", true)
}
