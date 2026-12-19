// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_legacy_unbalanced_end(_ r: Recorder) {
    let old = UIGraphicsGetCurrentContext()
    UIGraphicsEndImageContext()
    r.record("restored", UIGraphicsGetCurrentContext() === old)
}
