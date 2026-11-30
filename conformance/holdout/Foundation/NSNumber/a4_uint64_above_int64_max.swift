// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a4_uint64_above_int64_max(_ r: Recorder) {
    let n = NSNumber(value: UInt64(Int64.max) + 5)
    r.record("int64Value", String(n.int64Value))
    r.record("intValue", String(n.intValue))
    r.record("uint64Value", String(n.uint64Value))
}
