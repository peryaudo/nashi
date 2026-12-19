// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_replacement_clears_previous(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 86, height: 93))
    let first = UIViewController()
    let second = UIViewController()
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = first
    window.makeKeyAndVisible()
    let old = first.view!
    window.rootViewController = second
    r.record("oldAttached", old.window === window)
    r.record("oldParented", old.superview != nil)
    r.record("secondLoaded", second.isViewLoaded)
    r.record("rootIsFirst", window.rootViewController === first)
    r.record("rootIsSecond", window.rootViewController === second)
    r.record("rootAbsent", window.rootViewController == nil)
    r.record("children", window.subviews.count)
}
