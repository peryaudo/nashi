// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TextInput_key_input_assigned_during_focus(_ r: Recorder) {
    let original = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 240, height: 240))
    let controller = UIViewController()
    let field = UITextField(frame: CGRect(x: 10, y: 30, width: 180, height: 40))
    controller.view.addSubview(field)
    window.rootViewController = controller
    window.makeKeyAndVisible()
    defer {
        if field.isFirstResponder { _ = field.resignFirstResponder() }
        window.isHidden = true
        original?.makeKey()
    }
    r.record("acquired", field.becomeFirstResponder())
    field.text = "abcd"
    let input: any UIKeyInput = field
    r.record("beforeEdit", field.text)
    input.insertText("XY")
    r.record("afterInsert", field.text)
    input.deleteBackward()
    r.record("afterFirstDelete", field.text)
    input.deleteBackward()
    r.record("afterSecondDelete", field.text)
    input.deleteBackward()
    r.record("afterThirdDelete", field.text)
    r.record("stillFocused", field.isFirstResponder)
}
