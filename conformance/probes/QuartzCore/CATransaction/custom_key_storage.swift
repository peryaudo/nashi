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
func probe_QuartzCore_CATransaction_custom_key_storage(_ r: Recorder) {
    final class Token {}
    let token = Token()
    CATransaction.flush()
    CATransaction.begin()
    r.record("unset", seen(CATransaction.value(forKey: "probeKey")))
    CATransaction.setValue(token, forKey: "probeKey")
    r.record("sameObject", (CATransaction.value(forKey: "probeKey") as? Token) === token)
    CATransaction.setValue("text", forKey: "probeKey")
    r.record("replaced", seen(CATransaction.value(forKey: "probeKey")))
    CATransaction.setValue(12, forKey: "otherKey")
    r.record("other", seen(CATransaction.value(forKey: "otherKey")))
    r.record("first", seen(CATransaction.value(forKey: "probeKey")))
    CATransaction.commit()
    CATransaction.flush()
}
