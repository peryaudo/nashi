// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor private func hostRoot() -> (view: UIView?, done: () -> Void) {
    let original = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
    let fallback = original == nil ? UIWindow(frame: UIScreen.main.bounds) : nil
    if let fallback {
        fallback.rootViewController = UIViewController()
        fallback.makeKeyAndVisible()
    }
    let view = (original ?? fallback)?.rootViewController?.view
    return (view, {
        fallback?.isHidden = true
        fallback?.rootViewController = nil
    })
}

@MainActor
func probe_UIKit_ObjectAccessibility_hint_and_value_written_on_views(_ r: Recorder) {
    let host = hostRoot()
    defer { host.done() }
    guard let root = host.view else {
        r.record("rootAvailable", false)
        return
    }
    let view = UIView()
    let label = UILabel()
    label.text = "Title"
    view.accessibilityHint = "Opens details"
    label.accessibilityHint = "Reads the title"
    r.record("detachedViewHint", view.accessibilityHint)
    r.record("detachedLabelHint", label.accessibilityHint)
    root.addSubview(view)
    root.addSubview(label)
    defer {
        view.removeFromSuperview()
        label.removeFromSuperview()
    }
    root.layoutIfNeeded()
    r.record("attachedViewHint", view.accessibilityHint)
    r.record("attachedLabelHint", label.accessibilityHint)
    label.accessibilityLabel = "Heading"
    label.text = "Changed"
    r.record("labelHintAfterTextChange", label.accessibilityHint)
    r.record("labelText", label.accessibilityLabel)
    view.accessibilityHint = nil
    label.accessibilityHint = ""
    r.record("removedViewHint", view.accessibilityHint)
    r.record("emptyLabelHint", label.accessibilityHint)
    view.accessibilityHint = "kept view"
    label.accessibilityHint = "kept label"
    view.removeFromSuperview()
    label.removeFromSuperview()
    r.record("viewHintAfterRemoval", view.accessibilityHint)
    r.record("labelHintAfterRemoval", label.accessibilityHint)
}
