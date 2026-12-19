// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class TouchLifetimeTarget: NSObject {
    @objc func act() {}
}

@MainActor
func probe_UIKit_TouchEvents_recognizer_target_lifetime(_ r: Recorder) {
    var target: TouchLifetimeTarget? = TouchLifetimeTarget()
    weak var weakTarget = target
    let g = UITapGestureRecognizer(target: target, action: #selector(TouchLifetimeTarget.act))
    target = nil
    r.record("retained", weakTarget != nil)
    withExtendedLifetime(g) {}
}
