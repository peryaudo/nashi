// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit


@MainActor
func probe_UIKit_UINavigationController_bar_frame_set_by_app(_ r: Recorder) {
    let navigation = UINavigationController(rootViewController: UIViewController())
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
    window.rootViewController = navigation
    window.isHidden = false
    defer { window.isHidden = true }
    ProbeRunLoop.run(for: 0.05)
    navigation.navigationBar.frame = CGRect(x: 10, y: 100, width: 200, height: 60)
    r.record("set", navigation.navigationBar.frame, as: .geometry)
    navigation.view.setNeedsLayout()
    ProbeRunLoop.run(for: 0.05)
    r.record("afterTurn", navigation.navigationBar.frame, as: .geometry)
}
