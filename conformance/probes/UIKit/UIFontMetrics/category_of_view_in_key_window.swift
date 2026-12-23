// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIFontMetrics_category_of_view_in_key_window(_ r: Recorder) {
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
    let view = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
    root.view.addSubview(view)
    defer { view.removeFromSuperview() }
    root.view.layoutIfNeeded()
    r.record("inWindow", view.window != nil)
    r.record("category", view.traitCollection.preferredContentSizeCategory.rawValue)
}
