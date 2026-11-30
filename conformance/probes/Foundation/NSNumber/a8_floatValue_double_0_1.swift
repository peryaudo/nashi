// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a8_floatValue_double_0_1(_ r: Recorder) {
    let n = NSNumber(value: Double(0.1))
    let f = n.floatValue
    r.record("floatValue", String(f))
    r.record("bits", String(f.bitPattern, radix: 16))
    r.record("isNaN", f.isNaN)
}
