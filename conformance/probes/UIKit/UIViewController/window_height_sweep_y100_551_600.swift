// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_window_height_sweep_y100_551_600(_ r: Recorder) {
    func edges(_ view: UIView) -> [Double] {
        let i = view.safeAreaInsets
        return [Double(i.top), Double(i.left), Double(i.bottom), Double(i.right)]
    }
    func rect(_ value: CGRect) -> [Double] {
        [Double(value.origin.x), Double(value.origin.y), Double(value.width), Double(value.height)]
    }

    let controller = UIViewController()
    let window = UIWindow(frame: CGRect(x: 40, y: 100, width: 300, height: 551))
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = controller
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.03)
    var samples: [[String: Any]] = []
    for height in 551...600 {
        window.frame = CGRect(x: 40, y: 100, width: 300, height: CGFloat(height))
        window.layoutIfNeeded()
        ProbeRunLoop.turn()
        let root = controller.view!
        samples.append([
            "requestedHeight": height,
            "windowInsets": edges(window), "rootInsets": edges(root),
            "windowFrame": rect(window.frame), "windowBounds": rect(window.bounds),
            "rootFrame": rect(root.frame), "rootBounds": rect(root.bounds)
        ])
    }
    r.record("samples", samples)
}
