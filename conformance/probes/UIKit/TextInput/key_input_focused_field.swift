// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TextInput_key_input_focused_field(_ r: Recorder) {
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
    let input: any UIKeyInput = field
    input.insertText("ab")
    input.insertText("c")
    r.record("afterInsert", field.text)
    r.record("hasTextAfterInsert", input.hasText)
    input.deleteBackward()
    r.record("afterDelete", field.text)
    r.record("stillFocused", field.isFirstResponder)
}
