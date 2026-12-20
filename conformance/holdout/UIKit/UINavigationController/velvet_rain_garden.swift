// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_velvet_rain_garden(_ r: Recorder) {
    let a = UIViewController()
    a.view.backgroundColor = .white
    a.title = "Archive"
    let nav = UINavigationController(rootViewController: a)
    nav.navigationBar.prefersLargeTitles = true
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = nav
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.06)
    r.snapshotCurrent("hierarchy", nav.view)
}
