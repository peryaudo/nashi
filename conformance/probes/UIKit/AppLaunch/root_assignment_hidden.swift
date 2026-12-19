// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_root_assignment_hidden(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 3, y: 8, width: 150, height: 220))
    let controller = UIViewController()
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = controller
    r.record("loaded", controller.isViewLoaded)
    r.record("attached", controller.viewIfLoaded?.window === window)
    r.record("subviewCount", window.subviews.count)
}
