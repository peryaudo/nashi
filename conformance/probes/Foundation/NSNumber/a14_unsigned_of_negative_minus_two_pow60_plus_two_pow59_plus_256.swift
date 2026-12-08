// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a14_unsigned_of_negative_minus_two_pow60_plus_two_pow59_plus_256(_ r: Recorder) {
    let n = NSNumber(value: Double(-((Int64(1) << 60) + (Int64(1) << 59) + 256)))
    r.record("uint64Value", String(n.uint64Value))
    r.record("uintValue", String(n.uintValue))
    r.record("int64Value", String(n.int64Value))
    r.record("stringValue", n.stringValue)
}
