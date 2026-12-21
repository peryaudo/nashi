// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AccessibilityBasics_compile_UIView_accessibilityValue(_ r: Recorder) {
    let _: (UIView) -> String? = { $0.accessibilityValue }
    let _: (UIView, String?) -> Void = { $0.accessibilityValue = $1 }
    r.record("compiled", true)
}
