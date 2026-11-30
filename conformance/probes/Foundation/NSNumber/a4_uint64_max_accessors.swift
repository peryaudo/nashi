// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a4_uint64_max_accessors(_ r: Recorder) {
    let n = NSNumber(value: UInt64.max)
    r.record("int64Value", String(n.int64Value))
    r.record("intValue", String(n.intValue))
    r.record("uint64Value", String(n.uint64Value))
    r.record("doubleValue", String(n.doubleValue))
    r.record("floatValue", String(n.floatValue))
    r.record("boolValue", n.boolValue)
}
