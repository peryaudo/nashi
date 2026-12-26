// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor private func hostRoot() -> (view: UIView?, done: () -> Void) {
    let original = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
    let fallback = original == nil ? UIWindow(frame: UIScreen.main.bounds) : nil
    if let fallback {
        fallback.rootViewController = UIViewController()
        fallback.makeKeyAndVisible()
    }
    let view = (original ?? fallback)?.rootViewController?.view
    return (view, {
        fallback?.isHidden = true
        fallback?.rootViewController = nil
    })
}

@MainActor
func probe_UIKit_ObjectAccessibility_activate_container_views(_ r: Recorder) {
    let host = hostRoot()
    defer { host.done() }
    guard let root = host.view else {
        r.record("rootAvailable", false)
        return
    }
    let search = UISearchBar(frame: CGRect(x: 0, y: 60, width: 300, height: 56))
    let scroll = UIScrollView(frame: CGRect(x: 0, y: 130, width: 300, height: 100))
    scroll.contentSize = CGSize(width: 300, height: 400)
    let refresh = UIRefreshControl()
    scroll.refreshControl = refresh
    root.addSubview(search)
    root.addSubview(scroll)
    defer {
        search.removeFromSuperview()
        scroll.removeFromSuperview()
    }
    root.layoutIfNeeded()
    r.record("search", search.accessibilityActivate())
    r.record("scroll", scroll.accessibilityActivate())
    r.record("refresh", refresh.accessibilityActivate())
    r.record("isRefreshing", refresh.isRefreshing)
    r.record("offsetY", Double(scroll.contentOffset.y), as: .geometry)
}
