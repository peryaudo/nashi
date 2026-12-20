// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TextInput_focus_never_focused_field(_ r: Recorder) {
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
    r.record("detached", [field.canBecomeFirstResponder, field.canResignFirstResponder, field.isFirstResponder, field.resignFirstResponder()])
    controller.view.addSubview(field)
    r.record("attached", [field.canBecomeFirstResponder, field.canResignFirstResponder, field.isFirstResponder, field.resignFirstResponder()])
}
