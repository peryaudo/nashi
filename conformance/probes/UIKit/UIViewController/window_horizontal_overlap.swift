// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_window_horizontal_overlap(_ r: Recorder) {
    func edges(_ view: UIView) -> [Double] {
        let insets = view.safeAreaInsets
        return [Double(insets.top), Double(insets.left), Double(insets.bottom), Double(insets.right)]
    }

    let controller = UIViewController()
    let window = UIWindow(frame: CGRect(x: 0, y: 100, width: 300, height: 600))
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = controller
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.06)
    r.record("initialRoot", edges(controller.view))
    r.record("initialWindow", edges(window))

    window.frame = CGRect(x: 40, y: 100, width: 300, height: 600)
    ProbeRunLoop.run(for: 0.06)
    r.record("shiftedRoot", edges(controller.view))
    r.record("shiftedWindow", edges(window))

    window.frame = CGRect(x: 40, y: 100, width: 150, height: 600)
    ProbeRunLoop.run(for: 0.06)
    r.record("narrowRoot", edges(controller.view))
    r.record("narrowWindow", edges(window))
}
