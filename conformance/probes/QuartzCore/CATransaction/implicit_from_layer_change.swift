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
func probe_QuartzCore_CATransaction_implicit_from_layer_change(_ r: Recorder) {
    func state() -> [Any] {
        [CATransaction.animationDuration(), CATransaction.disableActions(),
         seen(CATransaction.value(forKey: "probeKey"))]
    }
    let layer = CALayer()
    CATransaction.flush()
    layer.borderWidth = 2
    r.record("afterChange", state())
    CATransaction.setValue("v", forKey: "probeKey")
    CATransaction.setAnimationDuration(9)
    layer.borderWidth = 3
    r.record("set", state())
    ProbeRunLoop.run(for: 0.02)
    r.record("afterTurn", state())
    CATransaction.flush()
}
