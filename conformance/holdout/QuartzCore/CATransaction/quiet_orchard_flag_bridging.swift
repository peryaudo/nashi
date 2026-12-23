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
func probe_QuartzCore_CATransaction_quiet_orchard_flag_bridging(_ r: Recorder) {
    CATransaction.flush()
    CATransaction.begin()
    CATransaction.setValue(NSNumber(value: true), forKey: kCATransactionDisableActions)
    r.record("number", CATransaction.disableActions())
    CATransaction.setValue(Double(0), forKey: kCATransactionDisableActions)
    r.record("zero", CATransaction.disableActions())
    CATransaction.setValue("0", forKey: kCATransactionDisableActions)
    r.record("textZero", CATransaction.disableActions())
    CATransaction.setDisableActions(true)
    r.record("stored", seen(CATransaction.value(forKey: kCATransactionDisableActions)))
    CATransaction.setValue(Int(9), forKey: kCATransactionAnimationDuration)
    r.record("duration", CATransaction.animationDuration())
    CATransaction.commit()
    CATransaction.flush()
}
