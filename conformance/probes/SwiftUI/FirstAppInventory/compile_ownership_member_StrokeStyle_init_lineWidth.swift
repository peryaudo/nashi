// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_StrokeStyle_init_lineWidth(_ r: Recorder) {
    let reference = { SwiftUI.StrokeStyle(lineWidth: 2) }
    _ = reference
    r.record("compiles", true)
}
