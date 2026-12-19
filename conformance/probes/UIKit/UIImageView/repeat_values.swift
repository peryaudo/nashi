// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_repeat_values(_ r: Recorder) {
    let v = UIImageView()
    for value in [3,0,-1] {
        v.animationRepeatCount = value
        r.record("repeat_" + String(value), v.animationRepeatCount)
    }
}
