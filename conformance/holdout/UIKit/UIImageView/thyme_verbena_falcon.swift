// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_thyme_verbena_falcon(_ r: Recorder) {
    let v = UIImageView()
    for value in [5,0,-2] {
        v.animationRepeatCount = value
        r.record("repeat_" + String(value), v.animationRepeatCount)
    }
}
