// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_touch_initial(_ r: Recorder) {
    let touch = UITouch()
    r.record("phase", touch.phase.rawValue)
    r.record("type", touch.type.rawValue)
    r.record("tapCount", touch.tapCount)
    r.record("zeroTimestamp", touch.timestamp == 0)
    r.record("view", touch.view != nil)
    r.record("window", touch.window != nil)
    r.record("recognizerCount", touch.gestureRecognizers?.count)
    let location = touch.location(in: nil)
    r.record("location", [Double(location.x), Double(location.y)])
    let previous = touch.previousLocation(in: nil)
    r.record("previous", [Double(previous.x), Double(previous.y)])
}
