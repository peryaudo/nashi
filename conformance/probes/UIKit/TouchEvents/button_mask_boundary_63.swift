// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_button_mask_boundary_63(_ r: Recorder) {
    r.record("raw", UIEvent.ButtonMask.button(63).rawValue)
}
