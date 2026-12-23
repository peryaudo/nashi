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
func probe_QuartzCore_CATransaction_maple_terrace_custom_entry(_ r: Recorder) {
    CATransaction.flush()
    CATransaction.begin()
    CATransaction.setValue([4, 5], forKey: "maple")
    r.record("array", (CATransaction.value(forKey: "maple") as? [Int]) ?? [])
    CATransaction.begin()
    CATransaction.setValue("shade", forKey: "maple")
    r.record("inner", seen(CATransaction.value(forKey: "maple")))
    CATransaction.setValue(nil, forKey: "maple")
    r.record("cleared", (CATransaction.value(forKey: "maple") as? [Int]) ?? [])
    r.record("clearedState", CATransaction.value(forKey: "maple") == nil)
    CATransaction.commit()
    r.record("missing", seen(CATransaction.value(forKey: "terrace")))
    CATransaction.commit()
    CATransaction.flush()
}
