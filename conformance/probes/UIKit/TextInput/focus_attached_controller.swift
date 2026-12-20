// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

private final class EligibleController: UIViewController {
    override var canBecomeFirstResponder: Bool { true }
}

@MainActor
func probe_UIKit_TextInput_focus_attached_controller(_ r: Recorder) {
    let original = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 240, height: 240))
    let controller = EligibleController()
    window.rootViewController = controller
    window.makeKeyAndVisible()
    defer {
        window.isHidden = true
        original?.makeKey()
    }
    defer { if controller.isFirstResponder { _ = controller.resignFirstResponder() } }
    r.record("attached", controller.view.window === window)
    r.record("eligible", controller.canBecomeFirstResponder)
    r.record("acquired", controller.becomeFirstResponder())
    r.record("focused", controller.isFirstResponder)
}
