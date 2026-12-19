// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_NavigationLink_init_value(_ r: Recorder) {
    let reference = { SwiftUI.NavigationLink(value: 1) { SwiftUI.EmptyView() } }
    _ = reference
    r.record("compiles", true)
}
