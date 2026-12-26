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
func probe_UIKit_ObjectAccessibility_activate_text_field(_ r: Recorder) {
    let host = hostRoot()
    defer { host.done() }
    guard let root = host.view else {
        r.record("rootAvailable", false)
        return
    }
    let field = UITextField(frame: CGRect(x: 20, y: 80, width: 160, height: 36))
    r.record("detached", field.accessibilityActivate())
    r.record("detachedFirstResponder", field.isFirstResponder)
    root.addSubview(field)
    defer {
        field.resignFirstResponder()
        field.removeFromSuperview()
    }
    root.layoutIfNeeded()
    r.record("attached", field.accessibilityActivate())
    ProbeRunLoop.run(for: 0.2)
    r.record("firstResponder", field.isFirstResponder)
}
