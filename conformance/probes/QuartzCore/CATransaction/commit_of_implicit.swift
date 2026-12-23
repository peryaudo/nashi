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
func probe_QuartzCore_CATransaction_commit_of_implicit(_ r: Recorder) {
    CATransaction.flush()
    CATransaction.setAnimationDuration(3)
    CATransaction.setValue("v", forKey: "probeKey")
    CATransaction.commit()
    r.record("duration", CATransaction.animationDuration())
    r.record("key", seen(CATransaction.value(forKey: "probeKey")))
    CATransaction.flush()
}
