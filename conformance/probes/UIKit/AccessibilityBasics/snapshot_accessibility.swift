// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AccessibilityBasics_snapshot_accessibility(_ r: Recorder) {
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
    let child = UIView(frame: CGRect(x: 8, y: 9, width: 50, height: 20))
    view.addSubview(child)
    child.isAccessibilityElement = true
    child.accessibilityLabel = "Name"
    child.accessibilityValue = "Value"
    child.accessibilityTraits = [.header, .staticText]
    child.accessibilityFrame = CGRect(x: 10, y: 20, width: 50, height: 20)
    r.snapshotCurrent("active", view)
    child.isAccessibilityElement = false
    r.snapshotCurrent("inactive", view)
}
