// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

private final class InputView: UIView, UIKeyInput {
    var permitsAcquisition = true
    var permitsResignation = true
    var text = ""
    override var canBecomeFirstResponder: Bool { permitsAcquisition }
    override var canResignFirstResponder: Bool { permitsResignation }
    var hasText: Bool { !text.isEmpty }
    func insertText(_ text: String) { self.text.append(contentsOf: text) }
    func deleteBackward() { if !text.isEmpty { text.removeLast() } }
}

@MainActor
func probe_UIKit_TouchEvents_focus_default_responder(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 240, height: 240))
    let controller = UIViewController()
    let first = InputView(frame: CGRect(x: 10, y: 30, width: 100, height: 40))
    let second = InputView(frame: CGRect(x: 10, y: 90, width: 100, height: 40))
    controller.view.addSubview(first)
    controller.view.addSubview(second)
    window.rootViewController = controller
    window.makeKeyAndVisible()
    defer {
        first.permitsResignation = true
        second.permitsResignation = true
        if first.isFirstResponder { _ = first.resignFirstResponder() }
        if second.isFirstResponder { _ = second.resignFirstResponder() }
        window.isHidden = true
    }
    let view = UIView(frame: CGRect(x: 10, y: 140, width: 100, height: 40))
    controller.view.addSubview(view)
    r.record("eligible", [view.canBecomeFirstResponder, view.canResignFirstResponder])
    r.record("acquire", view.becomeFirstResponder())
    r.record("focused", view.isFirstResponder)
    r.record("resign", view.resignFirstResponder())
}
