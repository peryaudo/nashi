// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v11_value_of_same_size_uint8(_ r: Recorder) {
    let v_source: UInt8 = 200
    let v = withUnsafeBytes(of: v_source) { NSValue(bytes: $0.baseAddress!, objCType: "C") }
    r.record("uint8", v.value(of: UInt8.self).map { Int($0) })
    r.record("int8", v.value(of: Int8.self).map { Int($0) })
}
