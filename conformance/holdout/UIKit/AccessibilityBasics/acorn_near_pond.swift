// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AccessibilityBasics_acorn_near_pond(_ r: Recorder) {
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
    let view = UISwitch()
    view.frame = CGRect(x: 20, y: 40, width: 160, height: 44)
    view.setOn(true, animated: false)
    root.view.addSubview(view)
    defer { view.removeFromSuperview() }
    root.view.layoutIfNeeded()
    r.record("on.element", view.isAccessibilityElement)
    r.record("on.label", view.accessibilityLabel)
    r.record("on.value", view.accessibilityValue)
    r.record("on.traits", view.accessibilityTraits.rawValue)
    r.record("on.frame", rectValues(view.accessibilityFrame), as: .geometry)
    view.setOn(false, animated: false)
    r.record("off.element", view.isAccessibilityElement)
    r.record("off.label", view.accessibilityLabel)
    r.record("off.value", view.accessibilityValue)
    r.record("off.traits", view.accessibilityTraits.rawValue)
    r.record("off.frame", rectValues(view.accessibilityFrame), as: .geometry)
}
