// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_button_mask_negative(_ r: Recorder) {
    r.record("raw", UIEvent.ButtonMask.button(-1).rawValue)
}
