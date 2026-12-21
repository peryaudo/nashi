// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AccessibilityBasics_willow_beyond_fence(_ r: Recorder) {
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
    view.accessibilityFrame = CGRect(x: 12, y: 23, width: 45, height: 56)
    r.record("written", rectValues(view.accessibilityFrame), as: .geometry)
    view.frame.origin = CGPoint(x: 80, y: 100)
    r.record("moved", rectValues(view.accessibilityFrame), as: .geometry)
}
