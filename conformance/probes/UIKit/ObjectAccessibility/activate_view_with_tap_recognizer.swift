// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class TapTarget: NSObject {
    var taps = 0
    @objc func tapped() { taps += 1 }
}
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
func probe_UIKit_ObjectAccessibility_activate_view_with_tap_recognizer(_ r: Recorder) {
    let host = hostRoot()
    defer { host.done() }
    guard let root = host.view else {
        r.record("rootAvailable", false)
        return
    }
    let target = TapTarget()
    let view = UIView(frame: CGRect(x: 20, y: 60, width: 100, height: 40))
    view.addGestureRecognizer(UITapGestureRecognizer(target: target, action: #selector(TapTarget.tapped)))
    r.record("detached", view.accessibilityActivate())
    r.record("detachedTaps", target.taps)
    root.addSubview(view)
    defer { view.removeFromSuperview() }
    root.layoutIfNeeded()
    r.record("attached", view.accessibilityActivate())
    view.isAccessibilityElement = true
    r.record("attachedElement", view.accessibilityActivate())
    ProbeRunLoop.run(for: 0.2)
    r.record("taps", target.taps)
}
