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
func probe_QuartzCore_CATransaction_setters_under_keys(_ r: Recorder) {
    let function = CAMediaTimingFunction(controlPoints: 0.1, 0.2, 0.3, 0.4)
    CATransaction.flush()
    r.record("keys", [kCATransactionAnimationDuration, kCATransactionDisableActions,
                      kCATransactionAnimationTimingFunction, kCATransactionCompletionBlock])
    CATransaction.begin()
    CATransaction.setAnimationDuration(1.75)
    CATransaction.setDisableActions(true)
    CATransaction.setAnimationTimingFunction(function)
    CATransaction.setCompletionBlock {}
    let duration = CATransaction.value(forKey: kCATransactionAnimationDuration)
    let disabled = CATransaction.value(forKey: kCATransactionDisableActions)
    r.record("duration", seen(duration))
    r.record("durationIsNumber", duration is NSNumber)
    r.record("disabled", seen(disabled))
    r.record("disabledIsNumber", disabled is NSNumber)
    let stored = CATransaction.value(forKey: kCATransactionAnimationTimingFunction) as? CAMediaTimingFunction
    r.record("timingSameObject", stored === function)
    r.record("blockPresent", CATransaction.value(forKey: kCATransactionCompletionBlock) != nil)
    CATransaction.commit()
    CATransaction.flush()
}
