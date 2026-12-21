// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AccessibilityBasics_compile_UIAccessibilityTraits_notEnabled(_ r: Recorder) {
    let _: () -> UIAccessibilityTraits = { .notEnabled }
    r.record("compiled", true)
}
