// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_Text_equal(_ r: Recorder) {
    let reference: (Text, Text) -> Bool = { $0 == $1 }
    _ = reference
    r.record("compiles", true)
}
