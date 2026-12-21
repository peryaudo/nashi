// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

private final class TraversalInput: UIView, UIKeyInput {
    var eligible = true
    var onEligibility: (() -> Void)?
    override var canBecomeFirstResponder: Bool {
        onEligibility?()
        return eligible
    }
    var hasText: Bool { false }
    func insertText(_ text: String) {}
    func deleteBackward() {}
}

@MainActor
func probe_UIKit_TextInput_focus_plain_parent_eligibility_reversed(_ r: Recorder) {
    let original = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 240, height: 240))
    let controller = UIViewController()
    window.rootViewController = controller
    let parent = UIView(frame: CGRect(x: 0, y: 0, width: 240, height: 240))
    let candidate = TraversalInput(frame: CGRect(x: 10, y: 10, width: 100, height: 40))
    let hidden = TraversalInput(frame: CGRect(x: 10, y: 60, width: 100, height: 40))
    let ineligible = TraversalInput(frame: CGRect(x: 10, y: 110, width: 100, height: 40))
    hidden.isHidden = true
    ineligible.eligible = false
    parent.addSubview(ineligible)
    parent.addSubview(hidden)
    parent.addSubview(candidate)
    controller.view.addSubview(parent)
    window.makeKeyAndVisible()
    defer {
        if candidate.isFirstResponder { _ = candidate.resignFirstResponder() }
        if hidden.isFirstResponder { _ = hidden.resignFirstResponder() }
        if ineligible.isFirstResponder { _ = ineligible.resignFirstResponder() }
        window.isHidden = true
        original?.makeKey()
    }

    var order: [String] = []
    candidate.onEligibility = { order.append("candidate") }
    hidden.onEligibility = { order.append("hidden") }
    ineligible.onEligibility = { order.append("ineligible") }
    r.record("parentVisible", !parent.isHidden)
    r.record("attached", [candidate.window === window, hidden.window === window, ineligible.window === window])
    r.record("acquired", candidate.becomeFirstResponder())
    r.record("eligibilityOrder", order)
    r.record("focused", [candidate.isFirstResponder, hidden.isFirstResponder, ineligible.isFirstResponder])
}
