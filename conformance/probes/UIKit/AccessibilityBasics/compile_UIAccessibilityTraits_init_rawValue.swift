// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AccessibilityBasics_compile_UIAccessibilityTraits_init_rawValue(_ r: Recorder) {
    let _: (UInt64) -> UIAccessibilityTraits = { UIAccessibilityTraits(rawValue: $0) }
    r.record("compiled", true)
}
