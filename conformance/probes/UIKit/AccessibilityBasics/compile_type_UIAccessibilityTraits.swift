// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AccessibilityBasics_compile_type_UIAccessibilityTraits(_ r: Recorder) {
    let _: UIAccessibilityTraits.Type = UIAccessibilityTraits.self
    r.record("compiled", true)
}
