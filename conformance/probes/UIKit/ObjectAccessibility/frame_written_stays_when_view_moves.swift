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
func probe_UIKit_ObjectAccessibility_frame_written_stays_when_view_moves(_ r: Recorder) {
    let host = hostRoot()
    defer { host.done() }
    guard let root = host.view else {
        r.record("rootAvailable", false)
        return
    }
    let view = UIView(frame: CGRect(x: 10, y: 90, width: 50, height: 20))
    view.accessibilityFrame = CGRect(x: 7.5, y: 11, width: 13, height: 17)
    func read(_ key: String) {
        let f = view.accessibilityFrame
        r.record(key, [Double(f.origin.x), Double(f.origin.y), Double(f.width), Double(f.height)], as: .geometry)
    }
    root.addSubview(view)
    root.layoutIfNeeded()
    read("attached")
    view.frame = CGRect(x: 120, y: 300, width: 80, height: 60)
    read("moved")
    view.transform = CGAffineTransform(scaleX: 2, y: 2)
    read("scaled")
    view.removeFromSuperview()
    read("removed")
}
