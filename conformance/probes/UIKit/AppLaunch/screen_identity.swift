// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_screen_identity(_ r: Recorder) {
    let screen = UIScreen.main
    let window = UIWindow(frame: CGRect(x: 7, y: 12, width: 80, height: 90))
    r.record("sameMain", screen === UIScreen.main)
    r.record("windowScreen", window.screen === screen)
}
