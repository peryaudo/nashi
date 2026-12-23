// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_CATransaction_values_to_getters(_ r: Recorder) {
    CATransaction.flush()
    CATransaction.begin()
    CATransaction.setValue(Int(3), forKey: kCATransactionAnimationDuration)
    r.record("durationFromInt", CATransaction.animationDuration())
    CATransaction.setValue(Double(2.5), forKey: kCATransactionAnimationDuration)
    r.record("durationFromDouble", CATransaction.animationDuration())
    CATransaction.setValue(NSNumber(value: 4.25), forKey: kCATransactionAnimationDuration)
    r.record("durationFromNumber", CATransaction.animationDuration())
    CATransaction.setValue(true, forKey: kCATransactionDisableActions)
    r.record("disabledFromBool", CATransaction.disableActions())
    CATransaction.setValue(Int(0), forKey: kCATransactionDisableActions)
    r.record("disabledFromZero", CATransaction.disableActions())
    CATransaction.setValue(NSNumber(value: 7), forKey: kCATransactionDisableActions)
    r.record("disabledFromSeven", CATransaction.disableActions())
    CATransaction.commit()
    CATransaction.flush()
}
