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
func probe_UIKit_ObjectAccessibility_juniper_bell_tolls(_ r: Recorder) {
    let host = hostRoot()
    defer { host.done() }
    guard let root = host.view else {
        r.record("rootAvailable", false)
        return
    }
    let slider = UISlider()
    let field = UITextField()
    field.text = "abc"
    let image = UIImageView()
    let views: [(String, UIView)] = [("slider", slider), ("field", field), ("image", image)]
    for (key, view) in views {
        r.record(key + ".before", view.accessibilityHint)
        root.addSubview(view)
        view.accessibilityHint = "about " + key
        r.record(key + ".after", view.accessibilityHint)
        view.removeFromSuperview()
        r.record(key + ".removed", view.accessibilityHint)
    }
}
