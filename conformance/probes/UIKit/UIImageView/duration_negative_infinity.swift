// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_duration_negative_infinity(_ r: Recorder) {
    let v = UIImageView()
    v.animationDuration = -.infinity
    r.record("duration", v.animationDuration)
}
