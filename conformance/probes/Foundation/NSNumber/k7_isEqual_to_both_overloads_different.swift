// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_k7_isEqual_to_both_overloads_different(_ r: Recorder) {
    let n = NSNumber(value: Int32(7))
    let m = NSNumber(value: Int32(8))
    let v: NSValue = NSNumber(value: Double(8))
    r.record("numberToNumber", n.isEqual(to: m))
    r.record("numberToValue", n.isEqual(to: v))
    r.record("valueToNumber", v.isEqual(to: n))
}
