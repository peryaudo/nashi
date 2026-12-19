// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_window_default(_ r: Recorder) {
    let window = UIWindow()
    r.record("frame", window.frame, as: .geometry)
    r.record("hidden", window.isHidden)
    r.record("key", window.isKeyWindow)
    r.record("canBecomeKey", window.canBecomeKey)
    r.record("rootAbsent", window.rootViewController == nil)
}
