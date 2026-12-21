// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AccessibilityBasics_refresh_state(_ r: Recorder) {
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
    let scroll = UIScrollView(frame: CGRect(x: 20, y: 40, width: 160, height: 200))
    scroll.contentSize = CGSize(width: 160, height: 400)
    let view = UIRefreshControl()
    root.view.addSubview(scroll)
    defer {
        view.endRefreshing()
        scroll.refreshControl = nil
        scroll.removeFromSuperview()
    }
    scroll.refreshControl = view
    root.view.layoutIfNeeded()
    r.record("initial.element", view.isAccessibilityElement)
    r.record("initial.label", view.accessibilityLabel)
    r.record("initial.value", view.accessibilityValue)
    r.record("initial.traits", view.accessibilityTraits.rawValue)
    r.record("initial.frame", rectValues(view.accessibilityFrame), as: .geometry)
    view.beginRefreshing()
    r.record("refreshing.element", view.isAccessibilityElement)
    r.record("refreshing.label", view.accessibilityLabel)
    r.record("refreshing.value", view.accessibilityValue)
    r.record("refreshing.traits", view.accessibilityTraits.rawValue)
    r.record("refreshing.frame", rectValues(view.accessibilityFrame), as: .geometry)
}
