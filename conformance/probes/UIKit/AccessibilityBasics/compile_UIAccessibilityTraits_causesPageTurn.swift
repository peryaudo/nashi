// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AccessibilityBasics_compile_UIAccessibilityTraits_causesPageTurn(_ r: Recorder) {
    let _: () -> UIAccessibilityTraits = { .causesPageTurn }
    r.record("compiled", true)
}
