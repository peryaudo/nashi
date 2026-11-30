// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v10_raw_value_vs_number_double(_ r: Recorder) {
    let v_source: Double = 2.5
    let v = withUnsafeBytes(of: v_source) { NSValue(bytes: $0.baseAddress!, objCType: "d") }
    let n = NSNumber(value: Double(2.5))
    r.record("valueIsNumber", v is NSNumber)
    r.record("valueIsEqualToNumber", v.isEqual(to: n))
    r.record("numberIsEqualToValue", n.isEqual(to: v))
    r.record("valueIsEqualRoot", v.isEqual(n))
    r.record("numberIsEqualRoot", n.isEqual(v))
    r.record("equal", v == n)
    r.record("hashEqual", v.hash == n.hash)
}
