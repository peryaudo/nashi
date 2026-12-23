// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_CATransaction_duration_default(_ r: Recorder) {
    CATransaction.flush()
    r.record("noTransaction", CATransaction.animationDuration())
    CATransaction.begin()
    r.record("explicit", CATransaction.animationDuration())
    CATransaction.commit()
    r.record("afterCommit", CATransaction.animationDuration())
    CATransaction.flush()
    r.record("afterFlush", CATransaction.animationDuration())
}
