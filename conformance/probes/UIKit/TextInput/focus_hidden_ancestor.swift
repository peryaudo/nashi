// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class FocusView: UIView, UIKeyInput {
    var eligible = true
    var willing = true
    var events: [String] = []
    var onQuery: (() -> Void)?
    var onResign: (() -> Void)?
    override var canBecomeFirstResponder: Bool {
        events.append("eligible")
        onQuery?()
        return eligible
    }
    override var canResignFirstResponder: Bool {
        events.append("willing")
        return willing
    }
    override func resignFirstResponder() -> Bool {
        events.append("resign")
        onResign?()
        return super.resignFirstResponder()
    }
    override func willMove(toWindow newWindow: UIWindow?) {
        events.append(newWindow == nil ? "detach" : "attach")
        super.willMove(toWindow: newWindow)
    }
    var hasText: Bool { false }
    func insertText(_ text: String) {}
    func deleteBackward() {}
}

@MainActor
func probe_UIKit_TextInput_focus_hidden_ancestor(_ r: Recorder) {
    let original = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 240, height: 240))
    let controller = UIViewController()
    window.rootViewController = controller
    window.makeKeyAndVisible()
    defer {
        window.isHidden = true
        original?.makeKey()
    }
    let parent = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    parent.isHidden = true
    let child = FocusView(frame: .zero)
    parent.addSubview(child)
    controller.view.addSubview(parent)
    defer { if child.isFirstResponder { _ = child.resignFirstResponder() } }
    r.record("acquired", child.becomeFirstResponder())
    r.record("focused", child.isFirstResponder)
}
