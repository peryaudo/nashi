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
func probe_QuartzCore_CATransaction_flush_with_explicit_open(_ r: Recorder) {
    func state() -> [Any] {
        [CATransaction.animationDuration(), seen(CATransaction.value(forKey: "probeKey"))]
    }
    CATransaction.flush()
    CATransaction.setAnimationDuration(5)
    CATransaction.setValue("implicit", forKey: "probeKey")
    CATransaction.begin()
    CATransaction.setAnimationDuration(2)
    CATransaction.setValue("explicit", forKey: "probeKey")
    CATransaction.flush()
    r.record("insideAfterFlush", state())
    CATransaction.commit()
    r.record("afterCommit", state())
    CATransaction.flush()
    r.record("afterSecondFlush", state())
}
