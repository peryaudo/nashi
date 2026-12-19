// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit
import CoreGraphics

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_Path_init_cgPath(_ r: Recorder) {
    let reference = { (path: CoreGraphics.CGPath) in SwiftUI.Path(path) }
    _ = reference
    r.record("compiles", true)
}
