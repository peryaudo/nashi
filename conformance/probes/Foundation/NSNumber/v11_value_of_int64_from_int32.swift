// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v11_value_of_int64_from_int32(_ r: Recorder) {
    let v_source: Int32 = 7
    let v = withUnsafeBytes(of: v_source) { NSValue(bytes: $0.baseAddress!, objCType: "i") }
    r.record("objCType", String(cString: v.objCType))
    r.record("int64", v.value(of: Int64.self).map { String($0) })
}
