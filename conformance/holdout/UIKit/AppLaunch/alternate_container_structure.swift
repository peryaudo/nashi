// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_alternate_container_structure(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 190, height: 130))
    let controller = UIViewController()
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = controller
    window.makeKeyAndVisible()
    ProbeRunLoop.turn(2)
    r.record("hidden", window.isHidden)
    r.record("key", window.isKeyWindow)
    r.record("attached", controller.view.window === window)
    r.record("subviewCount", window.subviews.count)
    r.snapshot("hierarchy", window, size: window.bounds.size)
}
