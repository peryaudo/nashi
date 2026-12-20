// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class RefusingDelegate: NSObject, UITextFieldDelegate {
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool { false }
}

@MainActor
func probe_UIKit_TextInput_focus_field_eligibility(_ r: Recorder) {
    let original = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 240, height: 240))
    let controller = UIViewController()
    let field = UITextField(frame: CGRect(x: 10, y: 30, width: 180, height: 40))
    controller.view.addSubview(field)
    window.rootViewController = controller
    window.makeKeyAndVisible()
    defer {
        field.isEnabled = true
        field.isHidden = false
        field.delegate = nil
        if field.isFirstResponder { _ = field.resignFirstResponder() }
        window.isHidden = true
        original?.makeKey()
    }
    let refusingDelegate = RefusingDelegate()
    for mode in ["disabled", "hidden", "delegateRefuses"] {
        field.isEnabled = mode != "disabled"
        field.isHidden = mode == "hidden"
        field.delegate = mode == "delegateRefuses" ? refusingDelegate : nil
        r.record(mode + "Eligible", field.canBecomeFirstResponder)
        r.record(mode + "Result", field.becomeFirstResponder())
        r.record(mode + "Focused", field.isFirstResponder)
        if field.isFirstResponder { _ = field.resignFirstResponder() }
    }
}
