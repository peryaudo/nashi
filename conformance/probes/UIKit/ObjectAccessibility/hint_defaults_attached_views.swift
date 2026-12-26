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
func probe_UIKit_ObjectAccessibility_hint_defaults_attached_views(_ r: Recorder) {
    let host = hostRoot()
    defer { host.done() }
    guard let root = host.view else {
        r.record("rootAvailable", false)
        return
    }
    let label = UILabel()
    label.text = "Hello"
    let button = UIButton(type: .system)
    button.setTitle("Send", for: .normal)
    let toggle = UISwitch()
    let field = UITextField()
    field.placeholder = "Name"
    let views: [(String, UIView)] = [("view", UIView()), ("label", label), ("button", button), ("toggle", toggle), ("field", field)]
    for (index, entry) in views.enumerated() {
        entry.1.frame = CGRect(x: 20, y: 60 + CGFloat(index) * 50, width: 160, height: 40)
        root.addSubview(entry.1)
    }
    defer { views.forEach { $0.1.removeFromSuperview() } }
    root.layoutIfNeeded()
    for (key, view) in views {
        r.record(key + ".hint", view.accessibilityHint)
        r.record(key + ".elementsIsNil", view.accessibilityElements == nil)
    }
}
