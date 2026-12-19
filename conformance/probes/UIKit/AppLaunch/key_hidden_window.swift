// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_key_hidden_window(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    defer { window.isHidden = true }
    window.makeKey()
    r.record("hidden", window.isHidden)
    r.record("key", window.isKeyWindow)
}
