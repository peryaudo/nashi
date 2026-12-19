// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_type_Binding(_ r: Recorder) {
    _ = SwiftUI.Binding<Int>.self
    r.record("compiles", true)
}
