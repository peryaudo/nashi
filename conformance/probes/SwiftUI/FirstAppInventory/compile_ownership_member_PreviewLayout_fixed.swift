// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_PreviewLayout_fixed(_ r: Recorder) {
    let reference = { SwiftUI.PreviewLayout.fixed(width: 120, height: 80) }
    _ = reference
    r.record("compiles", true)
}
