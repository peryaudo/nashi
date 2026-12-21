// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AccessibilityBasics_scrolled_frame(_ r: Recorder) {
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
    let view = UIScrollView()
    view.frame = CGRect(x: 20, y: 40, width: 160, height: 140)
    root.view.addSubview(view)
    defer { view.removeFromSuperview() }
    root.view.layoutIfNeeded()
    view.contentSize = CGSize(width: 400, height: 300)
    let leaf = UIView(frame: CGRect(x: 85, y: 95, width: 25, height: 18))
    view.addSubview(leaf)
    view.contentOffset = CGPoint(x: 30, y: 40)
    root.view.layoutIfNeeded()
    r.record("frame", rectValues(leaf.accessibilityFrame), as: .geometry)
}
