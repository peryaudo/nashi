// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a7_nonintegral_double_minus_1e30(_ r: Recorder) {
    let n = NSNumber(value: Double(-1e30))
    r.record("intValue", String(n.intValue))
    r.record("int64Value", String(n.int64Value))
    r.record("uint64Value", String(n.uint64Value))
    r.record("int32Value", String(n.int32Value))
    r.record("int8Value", String(n.int8Value))
    r.record("boolValue", n.boolValue)
}
