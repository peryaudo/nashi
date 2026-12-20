// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_additional_exceeds_dimensions(_ r: Recorder) {
    let controller = UIViewController()
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = controller
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.06)

    let bounds = controller.view.bounds
    controller.additionalSafeAreaInsets = UIEdgeInsets(
        top: bounds.height + 10, left: bounds.width + 20,
        bottom: bounds.height + 30, right: bounds.width + 40
    )
    let immediate = controller.view.safeAreaInsets
    r.record("immediate", [Double(immediate.top), Double(immediate.left),
                           Double(immediate.bottom), Double(immediate.right)])
    ProbeRunLoop.run(for: 0.06)
    let settled = controller.view.safeAreaInsets
    r.record("settled", [Double(settled.top), Double(settled.left),
                         Double(settled.bottom), Double(settled.right)])
}
