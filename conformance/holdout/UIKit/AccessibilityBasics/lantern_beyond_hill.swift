// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AccessibilityBasics_lantern_beyond_hill(_ r: Recorder) {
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
    view.frame = CGRect(x: 35, y: 52, width: 170, height: 90)
    root.view.addSubview(view)
    defer { view.removeFromSuperview() }
    root.view.layoutIfNeeded()
    let middle = UIView(frame: CGRect(x: 17, y: 14, width: 100, height: 80))
    let leaf = UIView(frame: CGRect(x: 11, y: 15, width: 33, height: 22))
    view.addSubview(middle)
    middle.addSubview(leaf)
    root.view.layoutIfNeeded()
    r.record("frame", rectValues(leaf.accessibilityFrame), as: .geometry)
}
