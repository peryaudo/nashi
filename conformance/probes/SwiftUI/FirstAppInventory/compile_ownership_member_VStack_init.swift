// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_VStack_init(_ r: Recorder) {
    let reference = { SwiftUI.VStack { SwiftUI.EmptyView() } }
    _ = reference
    r.record("compiles", true)
}
