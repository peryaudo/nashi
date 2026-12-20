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

private final class DecisionDelegate: NSObject, UITextFieldDelegate {
    var allowBegin = true
    var allowEnd = true
    var events: [String] = []
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        events.append("begin")
        return allowBegin
    }
    func textFieldShouldEndEditing(_ textField: UITextField) -> Bool {
        events.append("end")
        return allowEnd
    }
}

@MainActor
func probe_UIKit_TextInput_focus_field_transfer_delegate(_ r: Recorder) {
    let original = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 240, height: 240))
    let controller = UIViewController()
    window.rootViewController = controller
    window.makeKeyAndVisible()
    defer {
        window.isHidden = true
        original?.makeKey()
    }
    let incumbent = UITextField(frame: .zero)
    let candidate = FocusView(frame: .zero)
    controller.view.addSubview(incumbent)
    controller.view.addSubview(candidate)
    let decision = DecisionDelegate()
    incumbent.delegate = decision
    defer {
        decision.allowEnd = true
        if incumbent.isFirstResponder { _ = incumbent.resignFirstResponder() }
        if candidate.isFirstResponder { _ = candidate.resignFirstResponder() }
    }
    r.record("initial", incumbent.becomeFirstResponder())
    decision.allowEnd = false
    decision.events.removeAll()
    r.record("blocked", candidate.becomeFirstResponder())
    r.record("blockedEvents", decision.events)
    r.record("blockedFocus", [incumbent.isFirstResponder, candidate.isFirstResponder])
    decision.allowEnd = true
    decision.events.removeAll()
    r.record("transfer", candidate.becomeFirstResponder())
    r.record("transferEvents", decision.events)
    decision.events.removeAll()
    r.record("back", incumbent.becomeFirstResponder())
    r.record("backEvents", decision.events)
    r.record("final", [incumbent.isFirstResponder, candidate.isFirstResponder])
}
