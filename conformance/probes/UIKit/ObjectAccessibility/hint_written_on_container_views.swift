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
func probe_UIKit_ObjectAccessibility_hint_written_on_container_views(_ r: Recorder) {
    let host = hostRoot()
    defer { host.done() }
    guard let root = host.view else {
        r.record("rootAvailable", false)
        return
    }
    let views: [(String, UIView)] = [("scroll", UIScrollView()), ("search", UISearchBar()), ("control", UIControl())]
    for (key, view) in views {
        view.accessibilityHint = "use " + key
        root.addSubview(view)
        r.record(key + ".attached", view.accessibilityHint)
        view.isHidden = true
        r.record(key + ".hidden", view.accessibilityHint)
        view.removeFromSuperview()
        view.accessibilityHint = nil
        r.record(key + ".cleared", view.accessibilityHint)
    }
}
