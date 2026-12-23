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
func probe_QuartzCore_CATransaction_implicit_value_lifetime(_ r: Recorder) {
    func state() -> [Any] {
        [CATransaction.animationDuration(), seen(CATransaction.value(forKey: "probeKey"))]
    }
    CATransaction.flush()
    CATransaction.setAnimationDuration(6)
    CATransaction.setValue("v", forKey: "probeKey")
    r.record("atOnce", state())
    CATransaction.begin()
    r.record("insideBegin", state())
    CATransaction.commit()
    r.record("afterCommit", state())
    CATransaction.flush()
    r.record("afterFlush", state())
    CATransaction.setAnimationDuration(8)
    CATransaction.setValue("w", forKey: "probeKey")
    ProbeRunLoop.run(for: 0.02)
    r.record("afterTurn", state())
    CATransaction.flush()
}
