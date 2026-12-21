// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AccessibilityBasics_compile_UIAccessibilityTraits_rawValue(_ r: Recorder) {
    let _: (UIAccessibilityTraits) -> UInt64 = { $0.rawValue }
    r.record("compiled", true)
}
