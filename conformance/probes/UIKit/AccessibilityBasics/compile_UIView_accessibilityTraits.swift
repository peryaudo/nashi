// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AccessibilityBasics_compile_UIView_accessibilityTraits(_ r: Recorder) {
    let _: (UIView) -> UIAccessibilityTraits = { $0.accessibilityTraits }
    let _: (UIView, UIAccessibilityTraits) -> Void = { $0.accessibilityTraits = $1 }
    r.record("compiled", true)
}
