// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AccessibilityBasics_copper_beside_river(_ r: Recorder) {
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
    let view = UIView()
    view.frame = CGRect(x: 20, y: 40, width: 160, height: 44)
    root.view.addSubview(view)
    defer { view.removeFromSuperview() }
    root.view.layoutIfNeeded()
    view.isAccessibilityElement = true
    view.accessibilityLabel = "Details"
    view.accessibilityValue = "42"
    view.accessibilityTraits = [.link, .selected]
    r.record("element", view.isAccessibilityElement)
    r.record("label", view.accessibilityLabel)
    r.record("value", view.accessibilityValue)
    r.record("traits", view.accessibilityTraits.rawValue)
    r.record("frame", rectValues(view.accessibilityFrame), as: .geometry)
    view.accessibilityLabel = nil
    view.accessibilityValue = nil
    r.record("clearedLabel", view.accessibilityLabel)
    r.record("clearedValue", view.accessibilityValue)
}
