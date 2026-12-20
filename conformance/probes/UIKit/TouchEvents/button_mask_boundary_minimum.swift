// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_button_mask_boundary_minimum(_ r: Recorder) {
    r.record("raw", UIEvent.ButtonMask.button(Int.min).rawValue)
}
