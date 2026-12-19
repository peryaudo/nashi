// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

#Preview(traits: .fixedLayout(width: 120, height: 80)) {
    SwiftUI.Text("Preview")
}

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_Preview_fixedLayout(_ r: Recorder) {
    r.record("compiles", true)
}
