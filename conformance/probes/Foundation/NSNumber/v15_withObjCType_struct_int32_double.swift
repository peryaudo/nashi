// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct NSNumberRawMixedV15 {
    var a: Int32
    var b: Double
}

func probe_Foundation_NSNumber_v15_withObjCType_struct_int32_double(_ r: Recorder) {
    let source = NSNumberRawMixedV15(a: 7, b: 2.5)
    let v = withUnsafeBytes(of: source) { NSValue($0.baseAddress!, withObjCType: "{Q=id}") }
    var out = NSNumberRawMixedV15(a: 0, b: 0)
    withUnsafeMutableBytes(of: &out) { v.getValue($0.baseAddress!, size: $0.count) }
    r.record("a", Int(out.a))
    r.record("b", String(out.b))
    r.record("size", MemoryLayout<NSNumberRawMixedV15>.size)
    r.record("objCType", String(cString: v.objCType))
}
