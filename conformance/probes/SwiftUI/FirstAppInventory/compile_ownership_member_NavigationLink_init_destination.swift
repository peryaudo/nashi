// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_NavigationLink_init_destination(_ r: Recorder) {
    let reference = { SwiftUI.NavigationLink(destination: SwiftUI.EmptyView()) { SwiftUI.EmptyView() } }
    _ = reference
    r.record("compiles", true)
}
