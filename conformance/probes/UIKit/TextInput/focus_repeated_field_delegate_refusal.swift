// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class DecisionDelegate: NSObject, UITextFieldDelegate {
    var allowBegin = true
    var allowEnd = true
    var events: [String] = []
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        events.append("begin")
        return allowBegin
    }
    func textFieldShouldEndEditing(_ textField: UITextField) -> Bool {
        events.append("end")
        return allowEnd
    }
}

@MainActor
func probe_UIKit_TextInput_focus_repeated_field_delegate_refusal(_ r: Recorder) {
    let original = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 240, height: 240))
    let controller = UIViewController()
    window.rootViewController = controller
    window.makeKeyAndVisible()
    defer {
        window.isHidden = true
        original?.makeKey()
    }
    let field = UITextField(frame: .zero)
    controller.view.addSubview(field)
    defer { if field.isFirstResponder { _ = field.resignFirstResponder() } }
    let decision = DecisionDelegate()
    field.delegate = decision
    r.record("initial", field.becomeFirstResponder())
    decision.allowBegin = false
    decision.events.removeAll()
    r.record("repeated", field.becomeFirstResponder())
    r.record("events", decision.events)
    r.record("focused", field.isFirstResponder)
}
