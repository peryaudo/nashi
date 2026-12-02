// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v14_withObjCType_round_trip_int32(_ r: Recorder) {
    let source: Int32 = -123456
    let v = withUnsafeBytes(of: source) { NSValue($0.baseAddress!, withObjCType: "i") }
    var out: Int32 = 0
    withUnsafeMutableBytes(of: &out) { v.getValue($0.baseAddress!, size: $0.count) }
    r.record("value", String(out))
    r.record("objCType", String(cString: v.objCType))
}
