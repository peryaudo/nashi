// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

private func seen(_ value: Any?) -> Any {
    guard let value else { return "nil" }
    if value is CAMediaTimingFunction { return "timingFunction" }
    if let string = value as? String { return "string:" + string }
    if let number = value as? NSNumber { return number.doubleValue }
    return "other"
}

@MainActor
func probe_QuartzCore_CATransaction_wrong_type_strings(_ r: Recorder) {
    CATransaction.flush()
    CATransaction.begin()
    CATransaction.setValue("2", forKey: kCATransactionAnimationDuration)
    r.record("duration", CATransaction.animationDuration())
    r.record("durationStored", seen(CATransaction.value(forKey: kCATransactionAnimationDuration)))
    CATransaction.setValue("2", forKey: kCATransactionDisableActions)
    r.record("disabled", CATransaction.disableActions())
    r.record("disabledStored", seen(CATransaction.value(forKey: kCATransactionDisableActions)))
    CATransaction.commit()
    CATransaction.flush()
}
