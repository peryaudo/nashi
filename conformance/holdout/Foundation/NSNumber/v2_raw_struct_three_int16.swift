// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct NSNumberRawTripleV2 {
    var a: Int16
    var b: Int16
    var c: Int16
}

func probe_Foundation_NSNumber_v2_raw_struct_three_int16(_ r: Recorder) {
    let v_source: NSNumberRawTripleV2 = NSNumberRawTripleV2(a: 1, b: -2, c: 3)
    let v = withUnsafeBytes(of: v_source) { NSValue(bytes: $0.baseAddress!, objCType: "{T=sss}") }
    var out: NSNumberRawTripleV2 = NSNumberRawTripleV2(a: 0, b: 0, c: 0)
    withUnsafeMutableBytes(of: &out) { v.getValue($0.baseAddress!, size: $0.count) }
    r.record("fields", [Int(out.a), Int(out.b), Int(out.c)])
    r.record("objCType", String(cString: v.objCType))
}
