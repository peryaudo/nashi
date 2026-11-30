// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a1_table_uint_zero(_ r: Recorder) {
    let n = NSNumber(value: UInt(0))
    r.record("boolValue", n.boolValue)
    r.record("intValue", String(n.intValue))
    r.record("uintValue", String(n.uintValue))
    r.record("floatValue", String(n.floatValue))
}
