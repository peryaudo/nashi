// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_type_Text(_ r: Recorder) {
    _ = SwiftUI.Text.self
    r.record("compiles", true)
}
