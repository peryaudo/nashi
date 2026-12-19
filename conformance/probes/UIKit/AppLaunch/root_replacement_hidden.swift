// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_root_replacement_hidden(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 6, y: 11, width: 120, height: 180))
    let first = UIViewController()
    let replacement = UIViewController()
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = first
    window.rootViewController = replacement
    r.record("firstLoaded", first.isViewLoaded)
    r.record("replacementLoaded", replacement.isViewLoaded)
    r.record("isReplacement", window.rootViewController === replacement)
    r.record("subviewCount", window.subviews.count)
}
