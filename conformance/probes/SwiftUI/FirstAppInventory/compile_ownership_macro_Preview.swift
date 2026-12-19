// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

#Preview {
    SwiftUI.Text("Preview")
}

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_macro_Preview(_ r: Recorder) {
    r.record("compiles", true)
}
