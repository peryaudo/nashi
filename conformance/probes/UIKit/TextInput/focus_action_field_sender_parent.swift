// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class ActionField: UITextField {
    var calls = 0
    @objc func nashiTextInputAction() { calls += 1 }
}
private final class ActionParent: UIView {
    var calls = 0
    @objc func nashiTextInputParentAction() { calls += 1 }
}
@MainActor
func probe_UIKit_TextInput_focus_action_field_sender_parent(_ r: Recorder) {
    let original = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 240, height: 240))
    let controller = UIViewController()
    window.rootViewController = controller
    window.makeKeyAndVisible()
    defer {
        window.isHidden = true
        original?.makeKey()
    }
    let field = ActionField(frame: .zero)
    let parent = ActionParent(frame: .zero)
    let sender = UIView(frame: .zero)
    parent.addSubview(sender)
    controller.view.addSubview(parent)
    controller.view.addSubview(field)
    defer { if field.isFirstResponder { _ = field.resignFirstResponder() } }
    r.record("initial", field.becomeFirstResponder())
    r.record("handled", UIApplication.shared.sendAction(#selector(ActionParent.nashiTextInputParentAction), to: nil, from: sender, for: nil))
    r.record("calls", [field.calls, parent.calls])
    r.record("focused", field.isFirstResponder)
}
