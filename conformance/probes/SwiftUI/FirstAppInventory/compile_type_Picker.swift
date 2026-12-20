// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_type_Picker(_ r: Recorder) {
    _ = Picker<Text, Int, Text>.self
    r.record("compiles", true)
}
