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
func probe_UIKit_TextInput_focus_nested_eligibility_traversal(_ r: Recorder) {
    let original = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 240, height: 240))
    let controller = UIViewController()
    window.rootViewController = controller
    let frame = CGRect(x: 0, y: 0, width: 100, height: 100)
    let parent = TraversalInput(frame: frame)
    let candidate = TraversalInput(frame: frame)
    let hidden = TraversalInput(frame: frame)
    let ineligible = TraversalInput(frame: frame)
    let sibling = TraversalInput(frame: frame)
    let hiddenContainer = UIView(frame: frame)
    let hiddenDescendant = TraversalInput(frame: frame)
    hidden.isHidden = true
    ineligible.eligible = false
    hiddenContainer.isHidden = true
    parent.addSubview(candidate)
    parent.addSubview(hidden)
    parent.addSubview(ineligible)
    hiddenContainer.addSubview(hiddenDescendant)
    controller.view.addSubview(parent)
    controller.view.addSubview(sibling)
    controller.view.addSubview(hiddenContainer)
    window.makeKeyAndVisible()
    defer {
        if candidate.isFirstResponder { _ = candidate.resignFirstResponder() }
        window.isHidden = true
        original?.makeKey()
    }

    var order: [String] = []
    parent.onEligibility = { order.append("parent") }
    candidate.onEligibility = { order.append("candidate") }
    hidden.onEligibility = { order.append("hidden") }
    ineligible.onEligibility = { order.append("ineligible") }
    sibling.onEligibility = { order.append("sibling") }
    hiddenDescendant.onEligibility = { order.append("hiddenDescendant") }

    order.removeAll()
    r.record("acquired", candidate.becomeFirstResponder())
    r.record("initialOrder", order)
    r.record("initialFocus", candidate.isFirstResponder)
    r.record("resigned", candidate.resignFirstResponder())

    controller.view.bringSubviewToFront(parent)
    parent.bringSubviewToFront(candidate)
    order.removeAll()
    r.record("reacquired", candidate.becomeFirstResponder())
    r.record("reordered", order)
    r.record("finalFocus", candidate.isFirstResponder)
}
