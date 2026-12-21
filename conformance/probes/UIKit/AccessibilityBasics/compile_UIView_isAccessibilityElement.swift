// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AccessibilityBasics_compile_UIView_isAccessibilityElement(_ r: Recorder) {
    let _: (UIView) -> Bool = { $0.isAccessibilityElement }
    let _: (UIView, Bool) -> Void = { $0.isAccessibilityElement = $1 }
    r.record("compiled", true)
}
