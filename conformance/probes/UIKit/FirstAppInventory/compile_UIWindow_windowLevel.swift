// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UIWindow_windowLevel(_ r: Recorder) {
    let reference = { (value: UIWindow, replacement: UIWindow.Level) -> UIWindow.Level in
        value.windowLevel = replacement
        return value.windowLevel
    }
    _ = reference
    r.record("compiles", true)
}
