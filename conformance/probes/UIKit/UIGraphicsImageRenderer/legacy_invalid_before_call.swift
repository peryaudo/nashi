// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_legacy_invalid_before_call(_ r: Recorder) {
    let before = UIGraphicsGetCurrentContext()
    r.record("currentNil", before == nil)
    r.record("imageNil", UIGraphicsGetImageFromCurrentImageContext() == nil)
}
