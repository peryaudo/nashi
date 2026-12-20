// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit
import CoreGraphics

@MainActor
func probe_UIKit_FirstAppInventory_compile_ownership_member_UIWindow_frame(_ r: Recorder) {
    let reference = { (window: UIKit.UIWindow) -> CoreGraphics.CGRect in window.frame }
    _ = reference
    r.record("compiles", true)
}
