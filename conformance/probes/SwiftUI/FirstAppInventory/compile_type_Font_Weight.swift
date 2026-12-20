// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_type_Font_Weight(_ r: Recorder) {
    _ = Font.Weight.self
    r.record("compiles", true)
}
