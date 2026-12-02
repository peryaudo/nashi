// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct NSNumberRawTripleV15 {
    var a: Int16
    var b: Int16
    var c: Int16
}

func probe_Foundation_NSNumber_v15_withObjCType_struct_three_int16(_ r: Recorder) {
    let source = NSNumberRawTripleV15(a: 3, b: -4, c: 300)
    let v = withUnsafeBytes(of: source) { NSValue($0.baseAddress!, withObjCType: "{T=sss}") }
    var out = NSNumberRawTripleV15(a: 0, b: 0, c: 0)
    withUnsafeMutableBytes(of: &out) { v.getValue($0.baseAddress!, size: $0.count) }
    r.record("fields", [Int(out.a), Int(out.b), Int(out.c)])
    r.record("objCType", String(cString: v.objCType))
}
