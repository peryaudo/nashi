// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_focus_text_field(_ r: Recorder) {
    let field = UITextField(frame: CGRect(x: 10, y: 30, width: 180, height: 40))
    r.record("detachedEligible", field.canBecomeFirstResponder)
    r.record("detachedFocused", field.isFirstResponder)

    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 240, height: 240))
    let controller = UIViewController()
    controller.view.addSubview(field)
    window.rootViewController = controller
    window.makeKeyAndVisible()
    defer {
        if field.isFirstResponder { _ = field.resignFirstResponder() }
        window.isHidden = true
    }

    r.record("windowIsKey", window.isKeyWindow)
    r.record("attachedEligible", field.canBecomeFirstResponder)
    r.record("beforeAcquisition", field.isFirstResponder)
    r.record("acquired", field.becomeFirstResponder())
    r.record("afterAcquisition", field.isFirstResponder)
    r.record("resignationEligible", field.canResignFirstResponder)
    r.record("resigned", field.resignFirstResponder())
    r.record("afterResignation", field.isFirstResponder)

    field.removeFromSuperview()
    r.record("removedEligible", field.canBecomeFirstResponder)
    r.record("removedFocused", field.isFirstResponder)
}
