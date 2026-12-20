// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit
import CoreGraphics

@MainActor
func probe_UIKit_FirstAppInventory_compile_ownership_member_UIWindow_Level_rawValue(_ r: Recorder) {
    let reference = { (level: UIKit.UIWindow.Level) -> CGFloat in level.rawValue }
    _ = reference
    r.record("compiles", true)
}
