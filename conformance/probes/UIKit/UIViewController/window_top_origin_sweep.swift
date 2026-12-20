// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_window_top_origin_sweep(_ r: Recorder) {
    func edges(_ view: UIView) -> [Double] {
        let i = view.safeAreaInsets
        return [Double(i.top), Double(i.left), Double(i.bottom), Double(i.right)]
    }
    func rect(_ value: CGRect) -> [Double] {
        [Double(value.origin.x), Double(value.origin.y), Double(value.width), Double(value.height)]
    }

    let controller = UIViewController()
    let window = UIWindow(frame: CGRect(x: 40, y: 0, width: 300, height: 782))
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = controller
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.03)
    var samples: [[String: Any]] = []
    for y in [0, 20, 62, 63, 70, 80, 90, 100, 120, 140] {
        window.frame = CGRect(x: 40, y: CGFloat(y), width: 300, height: 782)
        window.layoutIfNeeded()
        ProbeRunLoop.turn()
        let root = controller.view!
        samples.append([
            "requestedY": y,
            "windowInsets": edges(window), "rootInsets": edges(root),
            "windowFrame": rect(window.frame), "windowBounds": rect(window.bounds),
            "rootFrame": rect(root.frame), "rootBounds": rect(root.bounds)
        ])
    }
    r.record("samples", samples)
}
