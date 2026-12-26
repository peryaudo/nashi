// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class NamedController: UIViewController {
    override var accessibilityHint: String? {
        get { "controller: " + (super.accessibilityHint ?? "nil") }
        set { super.accessibilityHint = newValue }
    }
    override var isAccessibilityElement: Bool {
        get { true }
        set { super.isAccessibilityElement = newValue }
    }
}

private final class NamedRecognizer: UITapGestureRecognizer {
    override var accessibilityHint: String? {
        get { "gesture: " + (super.accessibilityHint ?? "nil") }
        set { super.accessibilityHint = newValue }
    }
}

@MainActor
func probe_UIKit_ObjectAccessibility_override_in_controller_and_recognizer_subclasses(_ r: Recorder) {
    let controller = NamedController()
    let gesture = NamedRecognizer(target: nil, action: nil)
    let objects: [(String, NSObject)] = [("controller", controller), ("gesture", gesture)]
    for (key, object) in objects {
        r.record(key + ".before", object.accessibilityHint)
        object.accessibilityHint = "base " + key
        r.record(key + ".after", object.accessibilityHint)
        r.record(key + ".element", object.isAccessibilityElement)
    }
}
