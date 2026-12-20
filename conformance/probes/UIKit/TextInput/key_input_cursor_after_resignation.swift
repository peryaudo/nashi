// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TextInput_key_input_cursor_after_resignation(_ r: Recorder) {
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
    let input: any UIKeyInput = field
    field.text = "ab"
    r.record("acquired", field.becomeFirstResponder())
    r.record("resigned", field.resignFirstResponder())
    input.insertText("X")
    r.record("text", field.text)
    r.record("focused", field.isFirstResponder)
}
