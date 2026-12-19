// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_recognizer_flags_storage(_ r: Recorder) {
    let g = UITapGestureRecognizer()
    g.isEnabled = false
    g.cancelsTouchesInView = false
    g.delaysTouchesBegan = true
    g.delaysTouchesEnded = false
    g.name = "example"
    g.buttonMaskRequired = .secondary
    r.record("enabled", g.isEnabled)
    r.record("flags", [g.cancelsTouchesInView, g.delaysTouchesBegan, g.delaysTouchesEnded])
    r.record("name", g.name)
    r.record("mask", g.buttonMaskRequired.rawValue)
    g.name = nil
    g.isEnabled = true
    r.record("resetName", g.name)
    r.record("resetEnabled", g.isEnabled)
}
