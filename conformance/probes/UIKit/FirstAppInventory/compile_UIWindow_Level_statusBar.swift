// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UIWindow_Level_statusBar(_ r: Recorder) {
    let reference = { () -> UIWindow.Level in UIWindow.Level.statusBar }
    _ = reference
    r.record("compiles", true)
}
