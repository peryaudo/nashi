// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_CATransaction_lock_nested_around_setter(_ r: Recorder) {
    CATransaction.flush()
    CATransaction.begin()
    CATransaction.lock()
    CATransaction.lock()
    CATransaction.setAnimationDuration(1.5)
    CATransaction.unlock()
    CATransaction.unlock()
    r.record("locked", CATransaction.animationDuration())
    CATransaction.commit()
    CATransaction.begin()
    CATransaction.setAnimationDuration(1.5)
    r.record("unlocked", CATransaction.animationDuration())
    CATransaction.commit()
    CATransaction.flush()
}
