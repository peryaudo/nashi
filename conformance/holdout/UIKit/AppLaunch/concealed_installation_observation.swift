// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_concealed_installation_observation(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 19, y: 3, width: 110, height: 72))
    let controller = UIViewController()
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = controller
    r.record("loaded", controller.isViewLoaded)
    r.record("attached", controller.viewIfLoaded?.window === window)
    r.record("subviewCount", window.subviews.count)
}
