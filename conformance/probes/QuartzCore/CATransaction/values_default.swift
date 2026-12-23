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
func probe_QuartzCore_CATransaction_values_default(_ r: Recorder) {
    let keys = [kCATransactionAnimationDuration, kCATransactionDisableActions,
                kCATransactionAnimationTimingFunction, kCATransactionCompletionBlock]
    CATransaction.flush()
    r.record("outside", keys.map { seen(CATransaction.value(forKey: $0)) })
    r.record("outsideDisabled", CATransaction.disableActions())
    r.record("outsideTimingNil", CATransaction.animationTimingFunction() == nil)
    r.record("outsideBlockNil", CATransaction.completionBlock() == nil)
    CATransaction.begin()
    r.record("inside", keys.map { seen(CATransaction.value(forKey: $0)) })
    r.record("insideDisabled", CATransaction.disableActions())
    r.record("insideTimingNil", CATransaction.animationTimingFunction() == nil)
    r.record("insideBlockNil", CATransaction.completionBlock() == nil)
    CATransaction.commit()
    CATransaction.flush()
}
