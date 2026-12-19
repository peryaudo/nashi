// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_Button_init_action_label(_ r: Recorder) {
    let reference = { SwiftUI.Button(action: {}, label: { SwiftUI.EmptyView() }) }
    _ = reference
    r.record("compiles", true)
}
