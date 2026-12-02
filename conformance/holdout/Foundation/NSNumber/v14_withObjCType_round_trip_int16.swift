// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v14_withObjCType_round_trip_int16(_ r: Recorder) {
    let source: Int16 = -2
    let v = withUnsafeBytes(of: source) { NSValue($0.baseAddress!, withObjCType: "s") }
    var out: Int16 = 0
    withUnsafeMutableBytes(of: &out) { v.getValue($0.baseAddress!, size: $0.count) }
    r.record("value", String(out))
    r.record("objCType", String(cString: v.objCType))
}
