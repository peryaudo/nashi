// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v15_withObjCType_one_byte_int8(_ r: Recorder) {
    let source: Int8 = -1
    let v = withUnsafeBytes(of: source) { NSValue($0.baseAddress!, withObjCType: "c") }
    var out: Int8 = 0
    withUnsafeMutableBytes(of: &out) { v.getValue($0.baseAddress!, size: $0.count) }
    r.record("value", Int(out))
    r.record("objCType", String(cString: v.objCType))
}
