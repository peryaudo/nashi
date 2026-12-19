// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_window_offset_frame(_ r: Recorder) {
    func rectValues(_ value: CGRect) -> [Double] {
        [Double(value.origin.x), Double(value.origin.y), Double(value.size.width), Double(value.size.height)]
    }
    let window = UIWindow(frame: CGRect(x: 13, y: 29, width: 117, height: 83))
    r.record("frame", rectValues(window.frame), as: .geometry)
    r.record("hidden", window.isHidden)
    r.record("key", window.isKeyWindow)
    r.record("canBecomeKey", window.canBecomeKey)
    r.record("rootAbsent", window.rootViewController == nil)
}
