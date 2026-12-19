// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_root_removes_visible_subview(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 120, height: 170))
    let child = UIView(frame: CGRect(x: 5, y: 7, width: 20, height: 30))
    defer { window.isHidden = true; window.rootViewController = nil }
    window.isHidden = false
    window.addSubview(child)
    window.rootViewController = UIViewController()
    r.record("parented", child.superview != nil)
    r.record("inWindow", child.window === window)
}
