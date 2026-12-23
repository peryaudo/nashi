// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_CATransaction_harbor_lantern_duration_scope(_ r: Recorder) {
    CATransaction.flush()
    CATransaction.begin()
    CATransaction.setAnimationDuration(0.75)
    CATransaction.begin()
    r.record("innerBefore", CATransaction.animationDuration())
    CATransaction.setAnimationDuration(11)
    CATransaction.begin()
    r.record("third", CATransaction.animationDuration())
    CATransaction.commit()
    CATransaction.commit()
    r.record("outer", CATransaction.animationDuration())
    CATransaction.commit()
    CATransaction.begin()
    r.record("fresh", CATransaction.animationDuration())
    CATransaction.commit()
    CATransaction.flush()
}
