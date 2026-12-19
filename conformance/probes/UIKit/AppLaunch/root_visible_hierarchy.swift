// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_root_visible_hierarchy(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 160, height: 240))
    let controller = UIViewController()
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = controller
    window.isHidden = false
    ProbeRunLoop.turn(2)
    r.record("hidden", window.isHidden)
    r.record("key", window.isKeyWindow)
    r.record("attached", controller.view.window === window)
    r.record("subviewCount", window.subviews.count)
    r.snapshot("hierarchy", window, size: window.bounds.size)
}
