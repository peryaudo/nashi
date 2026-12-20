// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class TapDefaultsTarget: NSObject {
    @objc func receive() {}
}

@MainActor
func probe_UIKit_TouchEvents_tap_target_defaults(_ r: Recorder) {
    let target = TapDefaultsTarget()
    let g = UITapGestureRecognizer(target: target, action: #selector(TapDefaultsTarget.receive))
    defer { withExtendedLifetime(target) {} }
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
