// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_button_mask_zero(_ r: Recorder) {
    r.record("raw", UIEvent.ButtonMask.button(0).rawValue)
}
