// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_pop_empty(_ r: Recorder) {
    let before = UIGraphicsGetCurrentContext()
    UIGraphicsPopContext()
    r.record("same", UIGraphicsGetCurrentContext() === before)
}
