// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a14_unsigned_of_negative_minus_two_pow62_plus_3072(_ r: Recorder) {
    let n = NSNumber(value: Double(-4611686018427390976.0))
    r.record("uint64Value", String(n.uint64Value))
    r.record("uintValue", String(n.uintValue))
    r.record("int64Value", String(n.int64Value))
    r.record("stringValue", n.stringValue)
}
