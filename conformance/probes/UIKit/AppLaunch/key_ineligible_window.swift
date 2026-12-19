// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class AppLaunchIneligibleWindow: UIWindow {
    override var canBecomeKey: Bool { false }
}

@MainActor
func probe_UIKit_AppLaunch_key_ineligible_window(_ r: Recorder) {
    let window = AppLaunchIneligibleWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    defer { window.isHidden = true }
    window.makeKeyAndVisible()
    r.record("hidden", window.isHidden)
    r.record("key", window.isKeyWindow)
    r.record("eligible", window.canBecomeKey)
}
