// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_fresh_detector_configuration(_ r: Recorder) {
    let g = UITapGestureRecognizer(target: nil, action: nil)
    r.record("state", g.state.rawValue)
    r.record("attached", g.view != nil)
    r.record("enabled", g.isEnabled)
    r.record("touchFlags", [g.cancelsTouchesInView, g.delaysTouchesBegan, g.delaysTouchesEnded])
    r.record("required", [g.numberOfTapsRequired, g.numberOfTouchesRequired])
    r.record("mask", g.buttonMaskRequired.rawValue)
    r.record("touches", g.numberOfTouches)
    r.record("name", g.name)
    r.record("delegate", g.delegate != nil)
    let location = g.location(in: nil)
    r.record("location", [Double(location.x), Double(location.y)])
}
