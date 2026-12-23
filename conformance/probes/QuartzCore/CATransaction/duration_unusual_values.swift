// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_CATransaction_duration_unusual_values(_ r: Recorder) {
    CATransaction.flush()
    CATransaction.begin()
    var results: [String] = []
    for input in [-1.0, Double.infinity, -Double.infinity, Double.nan] {
        CATransaction.setAnimationDuration(input)
        results.append(String(CATransaction.animationDuration()))
    }
    r.record("durations", results)
    CATransaction.commit()
    CATransaction.flush()
}
