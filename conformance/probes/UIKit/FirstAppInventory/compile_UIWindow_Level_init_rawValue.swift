// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UIWindow_Level_init_rawValue(_ r: Recorder) {
    let reference = { (value: CGFloat) -> UIWindow.Level in UIWindow.Level(rawValue: value) }
    _ = reference
    r.record("compiles", true)
}
