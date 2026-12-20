// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class CountingField: UITextField {
    var events: [String] = []
    override var canResignFirstResponder: Bool {
        events.append("willing")
        return super.canResignFirstResponder
    }
    override func resignFirstResponder() -> Bool {
        events.append("resign")
        return super.resignFirstResponder()
    }
    override func willMove(toWindow newWindow: UIWindow?) {
        events.append(newWindow == nil ? "detach" : "attach")
        super.willMove(toWindow: newWindow)
    }
}

@MainActor
func probe_UIKit_TextInput_focus_remove_field_order(_ r: Recorder) {
    let original = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 240, height: 240))
    let controller = UIViewController()
    window.rootViewController = controller
    window.makeKeyAndVisible()
    defer {
        window.isHidden = true
        original?.makeKey()
    }
    let child = CountingField(frame: .zero)
    controller.view.addSubview(child)
    defer { if child.isFirstResponder { _ = child.resignFirstResponder() } }
    child.text = "seed"
    r.record("initial", child.becomeFirstResponder())
    child.events.removeAll()
    child.removeFromSuperview()
    r.record("focused", child.isFirstResponder)
    r.record("events", child.events)
}
