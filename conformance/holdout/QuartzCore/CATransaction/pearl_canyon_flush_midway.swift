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
func probe_QuartzCore_CATransaction_pearl_canyon_flush_midway(_ r: Recorder) {
    CATransaction.flush()
    CATransaction.begin()
    CATransaction.setDisableActions(true)
    CATransaction.begin()
    CATransaction.setValue("echo", forKey: "pearl")
    CATransaction.flush()
    r.record("innerFlag", CATransaction.disableActions())
    r.record("innerEntry", seen(CATransaction.value(forKey: "pearl")))
    CATransaction.commit()
    r.record("outerFlag", CATransaction.disableActions())
    r.record("outerEntry", seen(CATransaction.value(forKey: "pearl")))
    CATransaction.commit()
    CATransaction.flush()
}
