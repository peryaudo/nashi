// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AccessibilityBasics_sparrow_across_meadow(_ r: Recorder) {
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
    view.text = "North"
    r.record("initial", view.accessibilityLabel)
    view.accessibilityLabel = "Heading"
    view.text = "South"
    r.record("changed", view.accessibilityLabel)
    view.accessibilityLabel = nil
    r.record("reset", view.accessibilityLabel)
}
