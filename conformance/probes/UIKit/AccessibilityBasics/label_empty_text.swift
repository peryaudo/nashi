// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AccessibilityBasics_label_empty_text(_ r: Recorder) {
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
    let view = UILabel()
    view.frame = CGRect(x: 20, y: 40, width: 160, height: 44)
    root.view.addSubview(view)
    defer { view.removeFromSuperview() }
    root.view.layoutIfNeeded()
    r.record("nil.element", view.isAccessibilityElement)
    r.record("nil.label", view.accessibilityLabel)
    r.record("nil.value", view.accessibilityValue)
    r.record("nil.traits", view.accessibilityTraits.rawValue)
    r.record("nil.frame", rectValues(view.accessibilityFrame), as: .geometry)
    view.text = ""
    r.record("empty.element", view.isAccessibilityElement)
    r.record("empty.label", view.accessibilityLabel)
    r.record("empty.value", view.accessibilityValue)
    r.record("empty.traits", view.accessibilityTraits.rawValue)
    r.record("empty.frame", rectValues(view.accessibilityFrame), as: .geometry)
}
