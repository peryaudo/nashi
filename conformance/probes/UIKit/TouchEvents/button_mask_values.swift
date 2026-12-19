// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_button_mask_values(_ r: Recorder) {
    r.record("primary", UIEvent.ButtonMask.primary.rawValue)
    r.record("secondary", UIEvent.ButtonMask.secondary.rawValue)
    r.record("buttons", (1...3).map { index in UIEvent.ButtonMask.button(index).rawValue })
    let combined: UIEvent.ButtonMask = [.primary, .secondary]
    r.record("combined", combined.rawValue)
}
