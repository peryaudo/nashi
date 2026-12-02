// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct NSNumberRawPairV15 {
    var a: Int32
    var b: Int32
}

func probe_Foundation_NSNumber_v15_withObjCType_struct_two_int32(_ r: Recorder) {
    let source = NSNumberRawPairV15(a: 7, b: -9)
    let v = withUnsafeBytes(of: source) { NSValue($0.baseAddress!, withObjCType: "{P=ii}") }
    var out = NSNumberRawPairV15(a: 0, b: 0)
    withUnsafeMutableBytes(of: &out) { v.getValue($0.baseAddress!, size: $0.count) }
    r.record("a", Int(out.a))
    r.record("b", Int(out.b))
    r.record("objCType", String(cString: v.objCType))
}
