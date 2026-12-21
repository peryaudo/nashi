// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AccessibilityBasics_compile_UIAccessibilityTraits_staticText(_ r: Recorder) {
    let _: () -> UIAccessibilityTraits = { .staticText }
    r.record("compiled", true)
}
