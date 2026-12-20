// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_Color_hash_into(_ r: Recorder) {
    let reference: (Color, inout Hasher) -> Void = { $0.hash(into: &$1) }
    _ = reference
    r.record("compiles", true)
}
