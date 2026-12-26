// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private func rectValues(_ f: CGRect) -> [Double] {
    [Double(f.origin.x), Double(f.origin.y), Double(f.width), Double(f.height)]
}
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
func probe_UIKit_ObjectAccessibility_frame_written_without_window(_ r: Recorder) {
    let host = hostRoot()
    defer { host.done() }
    guard let root = host.view else {
        r.record("rootAvailable", false)
        return
    }
    let object = NSObject()
    object.accessibilityFrame = CGRect(x: 10, y: 20, width: 30, height: 40)
    r.record("object", rectValues(object.accessibilityFrame), as: .geometry)
    let view = UIView(frame: CGRect(x: 5, y: 6, width: 70, height: 80))
    view.accessibilityFrame = CGRect(x: 100, y: 200, width: 11, height: 12)
    r.record("detached", rectValues(view.accessibilityFrame), as: .geometry)
    root.addSubview(view)
    defer { view.removeFromSuperview() }
    root.layoutIfNeeded()
    r.record("attached", rectValues(view.accessibilityFrame), as: .geometry)
    view.frame = CGRect(x: 30, y: 90, width: 50, height: 60)
    r.record("moved", rectValues(view.accessibilityFrame), as: .geometry)
}
