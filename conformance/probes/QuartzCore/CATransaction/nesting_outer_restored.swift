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
func probe_QuartzCore_CATransaction_nesting_outer_restored(_ r: Recorder) {
    let outer = CAMediaTimingFunction(controlPoints: 0.5, 0.25, 0.75, 1)
    func state() -> [Any] {
        [CATransaction.animationDuration(), CATransaction.disableActions(),
         CATransaction.animationTimingFunction() === outer, CATransaction.animationTimingFunction() == nil,
         CATransaction.completionBlock() != nil, seen(CATransaction.value(forKey: "outerKey")),
         seen(CATransaction.value(forKey: "innerKey"))]
    }
    CATransaction.flush()
    CATransaction.begin()
    CATransaction.setAnimationDuration(3.5)
    CATransaction.setDisableActions(true)
    CATransaction.setAnimationTimingFunction(outer)
    CATransaction.setCompletionBlock {}
    CATransaction.setValue("o", forKey: "outerKey")
    CATransaction.begin()
    CATransaction.setAnimationDuration(0.5)
    CATransaction.setDisableActions(false)
    CATransaction.setAnimationTimingFunction(CAMediaTimingFunction(name: .easeIn))
    CATransaction.setValue("changed", forKey: "outerKey")
    CATransaction.setValue("i", forKey: "innerKey")
    r.record("inner", state())
    CATransaction.commit()
    r.record("outer", state())
    CATransaction.commit()
    CATransaction.flush()
}
