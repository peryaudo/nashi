// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_legacy_unbalanced_pop(_ r: Recorder) {
    let old = UIGraphicsGetCurrentContext()
    UIGraphicsBeginImageContextWithOptions(CGSize(width: 20, height: 12), false, 1)
    let current = UIGraphicsGetCurrentContext()
    UIGraphicsPopContext()
    r.record("restored", UIGraphicsGetCurrentContext() === old)
    if UIGraphicsGetCurrentContext() === current { UIGraphicsEndImageContext() }
}
