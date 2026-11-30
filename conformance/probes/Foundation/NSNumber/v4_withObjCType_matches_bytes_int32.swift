// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v4_withObjCType_matches_bytes_int32(_ r: Recorder) {
    let x: Int32 = 12345
    let a = withUnsafeBytes(of: x) { NSValue(bytes: $0.baseAddress!, objCType: "i") }
    let b = withUnsafeBytes(of: x) { NSValue($0.baseAddress!, withObjCType: "i") }
    var outA: Int32 = 0
    withUnsafeMutableBytes(of: &outA) { a.getValue($0.baseAddress!, size: $0.count) }
    var outB: Int32 = 0
    withUnsafeMutableBytes(of: &outB) { b.getValue($0.baseAddress!, size: $0.count) }
    r.record("isEqual", a.isEqual(to: b))
    r.record("valueA", String(outA))
    r.record("valueB", String(outB))
    r.record("objCTypeA", String(cString: a.objCType))
    r.record("objCTypeB", String(cString: b.objCType))
}
