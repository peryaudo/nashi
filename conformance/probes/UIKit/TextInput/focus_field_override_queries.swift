// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class CountingField: UITextField {
    var eligibilityQueries = 0

    override var canBecomeFirstResponder: Bool {
        eligibilityQueries += 1
        return super.canBecomeFirstResponder
    }
}

private final class CountingDelegate: NSObject, UITextFieldDelegate {
    var calls = 0
    var allowsEditing = true

    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        calls += 1
        return allowsEditing
    }
}

@MainActor
func probe_UIKit_TextInput_focus_field_override_queries(_ r: Recorder) {
    let original = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 240, height: 240))
    let controller = UIViewController()
    let field = CountingField(frame: CGRect(x: 10, y: 30, width: 180, height: 40))
    controller.view.addSubview(field)
    window.rootViewController = controller
    window.makeKeyAndVisible()
    defer {
        if field.isFirstResponder { _ = field.resignFirstResponder() }
        window.isHidden = true
        original?.makeKey()
    }
    let delegate = CountingDelegate()
    field.delegate = delegate
    defer { field.delegate = nil }

    func resetCounts() {
        field.eligibilityQueries = 0
        delegate.calls = 0
    }

    resetCounts()
    r.record("eligible", field.canBecomeFirstResponder)
    r.record("eligibilityQueries", field.eligibilityQueries)
    r.record("eligibilityDelegateCalls", delegate.calls)

    resetCounts()
    r.record("acquired", field.becomeFirstResponder())
    r.record("acquisitionQueries", field.eligibilityQueries)
    r.record("acquisitionDelegateCalls", delegate.calls)
    r.record("focused", field.isFirstResponder)

    resetCounts()
    r.record("repeated", field.becomeFirstResponder())
    r.record("repeatQueries", field.eligibilityQueries)
    r.record("repeatDelegateCalls", delegate.calls)
    r.record("stillFocused", field.isFirstResponder)

    r.record("resigned", field.resignFirstResponder())
    delegate.allowsEditing = false
    resetCounts()
    r.record("refused", field.becomeFirstResponder())
    r.record("refusalQueries", field.eligibilityQueries)
    r.record("refusalDelegateCalls", delegate.calls)
    r.record("focusedAfterRefusal", field.isFirstResponder)
}
