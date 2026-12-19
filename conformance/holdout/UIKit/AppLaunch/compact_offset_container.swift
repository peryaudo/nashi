// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_compact_offset_container(_ r: Recorder) {
    func rectValues(_ value: CGRect) -> [Double] {
        [Double(value.origin.x), Double(value.origin.y), Double(value.size.width), Double(value.size.height)]
    }
    let window = UIWindow(frame: CGRect(x: 21, y: 9, width: 82, height: 146))
    r.record("frame", rectValues(window.frame), as: .geometry)
    r.record("hidden", window.isHidden)
    r.record("key", window.isKeyWindow)
    r.record("canBecomeKey", window.canBecomeKey)
    r.record("rootAbsent", window.rootViewController == nil)
}
