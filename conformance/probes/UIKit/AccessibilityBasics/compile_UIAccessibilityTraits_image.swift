// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AccessibilityBasics_compile_UIAccessibilityTraits_image(_ r: Recorder) {
    let _: () -> UIAccessibilityTraits = { .image }
    r.record("compiled", true)
}
