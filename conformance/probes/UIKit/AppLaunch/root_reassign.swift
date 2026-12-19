// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_root_reassign(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 120, height: 170))
    let first = UIViewController()
    let second = UIViewController()
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = first
    window.makeKeyAndVisible()
    let old = first.view!
    window.rootViewController = first
    r.record("oldAttached", old.window === window)
    r.record("oldParented", old.superview != nil)
    r.record("secondLoaded", second.isViewLoaded)
    r.record("rootIsFirst", window.rootViewController === first)
    r.record("rootIsSecond", window.rootViewController === second)
    r.record("rootAbsent", window.rootViewController == nil)
    r.record("children", window.subviews.count)
}
