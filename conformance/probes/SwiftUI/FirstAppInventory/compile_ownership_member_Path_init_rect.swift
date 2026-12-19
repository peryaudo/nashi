// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit
import CoreGraphics

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_Path_init_rect(_ r: Recorder) {
    let reference = { (rect: CoreGraphics.CGRect) in SwiftUI.Path(rect) }
    _ = reference
    r.record("compiles", true)
}
