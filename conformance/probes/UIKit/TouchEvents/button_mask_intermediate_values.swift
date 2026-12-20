// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_button_mask_intermediate_values(_ r: Recorder) {
    let numbers = Array(4...62)
    r.record("buttons", numbers)
    r.record("masks", numbers.map { UIEvent.ButtonMask.button($0).rawValue })
}
