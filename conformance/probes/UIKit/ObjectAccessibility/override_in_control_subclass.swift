// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class RatingControl: UIControl {
    var log: [String] = []
    override var isAccessibilityElement: Bool {
        get { super.isAccessibilityElement }
        set {
            log.append("element=\(newValue)")
            super.isAccessibilityElement = newValue
        }
    }
    override var accessibilityValue: String? {
        get { (super.accessibilityValue ?? "0") + " of 5 stars" }
        set {
            log.append("value=\(newValue ?? "nil")")
            super.accessibilityValue = newValue
        }
    }
    override var accessibilityTraits: UIAccessibilityTraits {
        get { super.accessibilityTraits.union(.adjustable) }
        set {
            log.append("traits=\(newValue.rawValue)")
            super.accessibilityTraits = newValue
        }
    }
}

@MainActor
func probe_UIKit_ObjectAccessibility_override_in_control_subclass(_ r: Recorder) {
    let control = RatingControl()
    let base: NSObject = control
    base.isAccessibilityElement = true
    base.accessibilityValue = "4"
    base.accessibilityTraits = .link
    r.record("element", base.isAccessibilityElement)
    r.record("value", base.accessibilityValue)
    r.record("traits", base.accessibilityTraits.rawValue)
    r.record("setterLog", control.log)
}
