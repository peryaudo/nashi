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
func probe_UIKit_ObjectAccessibility_pine_needle_falls(_ r: Recorder) {
    let host = hostRoot()
    defer { host.done() }
    guard let root = host.view else {
        r.record("rootAvailable", false)
        return
    }
    let log = Log()
    let slider = UISlider(frame: CGRect(x: 20, y: 80, width: 200, height: 34))
    slider.value = 0.5
    let segments = UISegmentedControl(items: ["One", "Two"])
    segments.frame = CGRect(x: 20, y: 140, width: 200, height: 32)
    segments.selectedSegmentIndex = 0
    let controls: [(String, UIControl)] = [("slider", slider), ("segments", segments)]
    for (key, control) in controls {
        observe(control, log)
        root.addSubview(control)
    }
    defer { controls.forEach { $0.1.removeFromSuperview() } }
    root.layoutIfNeeded()
    for (key, control) in controls {
        log.events = []
        r.record(key + ".result", control.accessibilityActivate())
        ProbeRunLoop.run(for: 0.1)
        r.record(key + ".events", log.events)
    }
    r.record("sliderValue", slider.value)
    r.record("selected", segments.selectedSegmentIndex)
}
