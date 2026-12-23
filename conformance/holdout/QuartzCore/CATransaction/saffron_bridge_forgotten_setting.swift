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
func probe_QuartzCore_CATransaction_saffron_bridge_forgotten_setting(_ r: Recorder) {
    CATransaction.flush()
    CATransaction.setDisableActions(true)
    CATransaction.setValue(21, forKey: "saffron")
    r.record("before", CATransaction.disableActions())
    ProbeRunLoop.run(for: 0.02)
    r.record("flag", CATransaction.disableActions())
    r.record("entry", seen(CATransaction.value(forKey: "saffron")))
    CATransaction.flush()
}
