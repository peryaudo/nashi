// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit
import CoreGraphics

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_Path_addRoundedRect(_ r: Recorder) {
    let reference = { (path: inout SwiftUI.Path, rect: CoreGraphics.CGRect, cornerSize: CoreGraphics.CGSize) in
        path.addRoundedRect(in: rect, cornerSize: cornerSize)
    }
    _ = reference
    r.record("compiles", true)
}
