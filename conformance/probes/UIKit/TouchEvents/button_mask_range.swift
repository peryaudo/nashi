// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_button_mask_range(_ r: Recorder) {
    r.record("masks", (0...65).map { number in UIEvent.ButtonMask.button(number).rawValue })
}
