// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_additional_bottom_negative_infinity(_ r: Recorder) {
    func edges(_ i: UIEdgeInsets) -> [Double] {
        [Double(i.top), Double(i.left), Double(i.bottom), Double(i.right)]
    }

    let controller = UIViewController()
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = controller
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.06)
    r.record("before", edges(controller.view.safeAreaInsets))

    var additional = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
    additional.bottom = -.infinity
    controller.additionalSafeAreaInsets = additional
    r.record("returned", true)
    r.record("stored", edges(controller.additionalSafeAreaInsets))
    r.record("immediate", edges(controller.view.safeAreaInsets))
    ProbeRunLoop.run(for: 0.06)
    r.record("settled", edges(controller.view.safeAreaInsets))
}
