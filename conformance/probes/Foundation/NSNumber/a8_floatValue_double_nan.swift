// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a8_floatValue_double_nan(_ r: Recorder) {
    let n = NSNumber(value: Double(Double.nan))
    let f = n.floatValue
    r.record("floatValue", String(f))
    r.record("bits", String(f.bitPattern, radix: 16))
    r.record("isNaN", f.isNaN)
}
