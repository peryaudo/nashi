// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AccessibilityBasics_ribbon_under_branch(_ r: Recorder) {
    func rectValues(_ rect: CGRect) -> [Double] {
        [Double(rect.origin.x), Double(rect.origin.y), Double(rect.width), Double(rect.height)]
    }
    let original = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
    let fallback = original == nil ? UIWindow(frame: UIScreen.main.bounds) : nil
    if let fallback {
        fallback.rootViewController = UIViewController()
        fallback.makeKeyAndVisible()
    }
    defer {
        fallback?.isHidden = true
        fallback?.rootViewController = nil
    }
    guard let root = (original ?? fallback)?.rootViewController else {
        r.record("rootAvailable", false)
        return
    }
    r.record("rootAvailable", true)
    let view = UITextField()
    view.frame = CGRect(x: 20, y: 40, width: 160, height: 44)
    root.view.addSubview(view)
    defer { view.removeFromSuperview() }
    root.view.layoutIfNeeded()
    r.record("empty.element", view.isAccessibilityElement)
    r.record("empty.label", view.accessibilityLabel)
    r.record("empty.value", view.accessibilityValue)
    r.record("empty.traits", view.accessibilityTraits.rawValue)
    r.record("empty.frame", rectValues(view.accessibilityFrame), as: .geometry)
    view.placeholder = "City"
    r.record("placeholder.element", view.isAccessibilityElement)
    r.record("placeholder.label", view.accessibilityLabel)
    r.record("placeholder.value", view.accessibilityValue)
    r.record("placeholder.traits", view.accessibilityTraits.rawValue)
    r.record("placeholder.frame", rectValues(view.accessibilityFrame), as: .geometry)
    view.text = "Oslo"
    r.record("filled.element", view.isAccessibilityElement)
    r.record("filled.label", view.accessibilityLabel)
    r.record("filled.value", view.accessibilityValue)
    r.record("filled.traits", view.accessibilityTraits.rawValue)
    r.record("filled.frame", rectValues(view.accessibilityFrame), as: .geometry)
}
