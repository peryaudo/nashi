// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v11_value_of_same_size(_ r: Recorder) {
    let v_source: Int32 = 7
    let v = withUnsafeBytes(of: v_source) { NSValue(bytes: $0.baseAddress!, objCType: "i") }
    r.record("int32", v.value(of: Int32.self).map { Int($0) })
    r.record("uint32", v.value(of: UInt32.self).map { Int($0) })
    r.record("float", v.value(of: Float.self).map { String($0.bitPattern, radix: 16) })
}
