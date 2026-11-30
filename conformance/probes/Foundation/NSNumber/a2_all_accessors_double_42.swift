// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a2_all_accessors_double_42(_ r: Recorder) {
    let n = NSNumber(value: Double(42))
    r.record("boolValue", n.boolValue)
    r.record("int8Value", String(n.int8Value))
    r.record("uint8Value", String(n.uint8Value))
    r.record("int16Value", String(n.int16Value))
    r.record("uint16Value", String(n.uint16Value))
    r.record("int32Value", String(n.int32Value))
    r.record("uint32Value", String(n.uint32Value))
    r.record("intValue", String(n.intValue))
    r.record("uintValue", String(n.uintValue))
    r.record("int64Value", String(n.int64Value))
    r.record("uint64Value", String(n.uint64Value))
    r.record("floatValue", String(n.floatValue))
    r.record("doubleValue", String(n.doubleValue))
    r.record("decimalValue", n.decimalValue.description)
}
