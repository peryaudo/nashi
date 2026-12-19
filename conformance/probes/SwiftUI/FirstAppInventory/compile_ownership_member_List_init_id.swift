// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_List_init_id(_ r: Recorder) {
    let reference = { SwiftUI.List([1], id: \.self) { _ in SwiftUI.EmptyView() } }
    _ = reference
    r.record("compiles", true)
}
