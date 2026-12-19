// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_Section_init_header(_ r: Recorder) {
    let reference = { SwiftUI.Section(header: SwiftUI.EmptyView()) { SwiftUI.EmptyView() } }
    _ = reference
    r.record("compiles", true)
}
