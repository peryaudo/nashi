// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor private final class Log {
    var events: [String] = []
}
@MainActor private func observe(_ control: UIControl, _ log: Log) {
    let events: [(String, UIControl.Event)] = [("down", .touchDown), ("upInside", .touchUpInside), ("primary", .primaryActionTriggered), ("changed", .valueChanged)]
    for (name, event) in events {
        control.addAction(UIAction { _ in log.events.append(name) }, for: event)
    }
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
func probe_UIKit_ObjectAccessibility_activate_switch(_ r: Recorder) {
    let host = hostRoot()
    defer { host.done() }
    guard let root = host.view else {
        r.record("rootAvailable", false)
        return
    }
    let control = UISwitch()
    let log = Log()
    observe(control, log)
    r.record("detached", control.accessibilityActivate())
    r.record("detachedEvents", log.events)
    log.events = []
    control.frame = CGRect(x: 20, y: 80, width: 160, height: 44)
    root.addSubview(control)
    defer { control.removeFromSuperview() }
    root.layoutIfNeeded()
    r.record("attached", control.accessibilityActivate())
    ProbeRunLoop.run(for: 0.2)
    r.record("attachedEvents", log.events)
    r.record("isOn", control.isOn)
    log.events = []
    r.record("again", control.accessibilityActivate())
    ProbeRunLoop.run(for: 0.2)
    r.record("isOnAgain", control.isOn)
    r.record("againEvents", log.events)
}
