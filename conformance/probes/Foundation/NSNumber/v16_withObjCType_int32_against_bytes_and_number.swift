// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v16_withObjCType_int32_against_bytes_and_number(_ r: Recorder) {
    let source: Int32 = 7
    let v = withUnsafeBytes(of: source) { NSValue($0.baseAddress!, withObjCType: "i") }
    let fromBytes = withUnsafeBytes(of: source) { NSValue(bytes: $0.baseAddress!, objCType: "i") }
    let n = NSNumber(value: Int32(7))
    r.record("valueOfInt32", v.value(of: Int32.self).map { String($0) } ?? "nil")
    r.record("isEqualToBytesValue", v.isEqual(to: fromBytes))
    r.record("hashEqualToBytesValue", v.hash == fromBytes.hash)
    r.record("valueIsNumber", v is NSNumber)
    r.record("valueIsEqualToNumber", v.isEqual(to: n))
    r.record("numberIsEqualToValue", n.isEqual(to: v))
    r.record("valueIsEqualRoot", v.isEqual(n))
    r.record("numberIsEqualRoot", n.isEqual(v))
    r.record("equal", v == n)
    r.record("hashEqualToNumber", v.hash == n.hash)
}
