// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_legacy_no_context(_ r: Recorder) {
    let before = UIGraphicsGetCurrentContext()
    r.record("nilImage", UIGraphicsGetImageFromCurrentImageContext() == nil)
    UIGraphicsEndImageContext()
    r.record("same", UIGraphicsGetCurrentContext() === before)
}
