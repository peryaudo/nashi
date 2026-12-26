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
func probe_UIKit_ObjectAccessibility_activate_views_and_label(_ r: Recorder) {
    let host = hostRoot()
    defer { host.done() }
    guard let root = host.view else {
        r.record("rootAvailable", false)
        return
    }
    r.record("detachedView", UIView().accessibilityActivate())
    r.record("detachedLabel", UILabel().accessibilityActivate())
    let view = UIView(frame: CGRect(x: 20, y: 60, width: 100, height: 40))
    let label = UILabel(frame: CGRect(x: 20, y: 120, width: 100, height: 40))
    label.text = "Press"
    label.isUserInteractionEnabled = true
    root.addSubview(view)
    root.addSubview(label)
    defer {
        view.removeFromSuperview()
        label.removeFromSuperview()
    }
    root.layoutIfNeeded()
    r.record("attachedView", view.accessibilityActivate())
    r.record("attachedLabel", label.accessibilityActivate())
    view.isAccessibilityElement = true
    view.accessibilityTraits = .button
    r.record("buttonTraitView", view.accessibilityActivate())
    let slider = UISlider(frame: CGRect(x: 20, y: 180, width: 180, height: 34))
    slider.value = 0.75
    let segments = UISegmentedControl(items: ["Day", "Week", "Month"])
    segments.frame = CGRect(x: 20, y: 240, width: 240, height: 32)
    segments.selectedSegmentIndex = 2
    r.record("detachedSlider", slider.accessibilityActivate())
    r.record("detachedSegments", segments.accessibilityActivate())
    root.addSubview(slider)
    root.addSubview(segments)
    defer {
        slider.removeFromSuperview()
        segments.removeFromSuperview()
    }
    root.layoutIfNeeded()
    r.record("attachedSlider", slider.accessibilityActivate())
    r.record("attachedSegments", segments.accessibilityActivate())
    r.record("sliderValue", Double(slider.value))
    r.record("selectedSegment", segments.selectedSegmentIndex)
}
