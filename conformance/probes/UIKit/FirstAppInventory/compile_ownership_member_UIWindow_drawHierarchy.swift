// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit
import CoreGraphics

@MainActor
func probe_UIKit_FirstAppInventory_compile_ownership_member_UIWindow_drawHierarchy(_ r: Recorder) {
    let reference = { (window: UIKit.UIWindow, rect: CoreGraphics.CGRect) in
        window.drawHierarchy(in: rect, afterScreenUpdates: false)
    }
    _ = reference
    r.record("compiles", true)
}
