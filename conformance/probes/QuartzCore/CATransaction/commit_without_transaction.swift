// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_CATransaction_commit_without_transaction(_ r: Recorder) {
    CATransaction.flush()
    CATransaction.begin()
    CATransaction.commit()
    CATransaction.commit()
    r.record("returned", true)
    CATransaction.begin()
    CATransaction.setAnimationDuration(4)
    r.record("nextBeginWorks", CATransaction.animationDuration())
    CATransaction.commit()
    CATransaction.flush()
}
