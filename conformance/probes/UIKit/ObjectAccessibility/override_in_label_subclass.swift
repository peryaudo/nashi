// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class OverridingLabel: UILabel {
    var log: [String] = []
    var superLabel: String?
    override var isAccessibilityElement: Bool {
        get { !super.isAccessibilityElement }
        set {
            log.append("element=\(newValue)")
            super.isAccessibilityElement = newValue
        }
    }
    override var accessibilityLabel: String? {
        get { "my " + (super.accessibilityLabel ?? "nil") }
        set {
            log.append("label=\(newValue ?? "nil")")
            super.accessibilityLabel = newValue
        }
    }
    override var accessibilityValue: String? {
        get { "my " + (super.accessibilityValue ?? "nil") }
        set { super.accessibilityValue = newValue }
    }
    override var accessibilityHint: String? {
        get { "my " + (super.accessibilityHint ?? "nil") }
        set { super.accessibilityHint = newValue }
    }
    override var accessibilityTraits: UIAccessibilityTraits {
        get { super.accessibilityTraits.union(.header) }
        set { super.accessibilityTraits = newValue }
    }
}
@MainActor private func reads(_ r: Recorder, _ key: String, _ base: NSObject) {
    r.record(key + ".element", base.isAccessibilityElement)
    r.record(key + ".label", base.accessibilityLabel)
    r.record(key + ".value", base.accessibilityValue)
    r.record(key + ".hint", base.accessibilityHint)
    r.record(key + ".traits", base.accessibilityTraits.rawValue)
}

@MainActor
func probe_UIKit_ObjectAccessibility_override_in_label_subclass(_ r: Recorder) {
    let view = OverridingLabel()
    view.text = "Total"
    let object: NSObject = view
    object.isAccessibilityElement = false
    object.accessibilityLabel = "sum"
    object.accessibilityValue = "zero"
    object.accessibilityTraits = .link
    reads(r, "initial", object)
    object.isAccessibilityElement = true
    object.accessibilityLabel = "given"
    object.accessibilityValue = "seven"
    object.accessibilityHint = "press"
    object.accessibilityTraits = .button
    reads(r, "written", object)
    let asView: UIView = view
    r.record("viewLabel", asView.accessibilityLabel)
    r.record("setterLog", view.log)
}
