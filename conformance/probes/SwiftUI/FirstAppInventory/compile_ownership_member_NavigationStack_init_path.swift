// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_NavigationStack_init_path(_ r: Recorder) {
    let reference = { SwiftUI.NavigationStack(path: SwiftUI.Binding.constant(SwiftUI.NavigationPath())) { SwiftUI.EmptyView() } }
    _ = reference
    r.record("compiles", true)
}
