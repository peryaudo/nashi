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
func probe_QuartzCore_CATransaction_wrong_type_timing(_ r: Recorder) {
    CATransaction.flush()
    CATransaction.begin()
    CATransaction.setValue(Int(7), forKey: kCATransactionAnimationTimingFunction)
    let function = CATransaction.animationTimingFunction()
    r.record("getterNil", function == nil)
    r.record("stored", seen(CATransaction.value(forKey: kCATransactionAnimationTimingFunction)))
    CATransaction.commit()
    CATransaction.flush()
}
