// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class ActivatingButton: UIButton {
    var calls = 0
    var superResult: Bool?
    override func accessibilityActivate() -> Bool {
        calls += 1
        superResult = super.accessibilityActivate()
        return true
    }
}
@MainActor private final class Log {
    var events: [String] = []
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
func probe_UIKit_ObjectAccessibility_activate_override_in_button_subclass(_ r: Recorder) {
    let host = hostRoot()
    defer { host.done() }
    guard let root = host.view else {
        r.record("rootAvailable", false)
        return
    }
    let log = Log()
    let button = ActivatingButton(type: .custom)
    button.addAction(UIAction { _ in log.events.append("upInside") }, for: .touchUpInside)
    button.frame = CGRect(x: 20, y: 80, width: 160, height: 44)
    root.addSubview(button)
    defer { button.removeFromSuperview() }
    root.layoutIfNeeded()
    let base: UIView = button
    r.record("result", base.accessibilityActivate())
    ProbeRunLoop.run(for: 0.2)
    r.record("superResult", button.superResult)
    r.record("calls", button.calls)
    r.record("events", log.events)
}
