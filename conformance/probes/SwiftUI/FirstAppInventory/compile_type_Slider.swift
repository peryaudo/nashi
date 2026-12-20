// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_type_Slider(_ r: Recorder) {
    _ = Slider<Text, Text>.self
    r.record("compiles", true)
}
