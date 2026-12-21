// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AccessibilityBasics_compile_UIView_accessibilityFrame(_ r: Recorder) {
    let _: (UIView) -> CGRect = { $0.accessibilityFrame }
    let _: (UIView, CGRect) -> Void = { $0.accessibilityFrame = $1 }
    r.record("compiled", true)
}
