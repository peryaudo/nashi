// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct NSNumberRawMixedV2 {
    var a: Int32
    var b: Double
}

func probe_Foundation_NSNumber_v2_raw_struct_int32_double(_ r: Recorder) {
    let v_source: NSNumberRawMixedV2 = NSNumberRawMixedV2(a: 7, b: 2.5)
    let v = withUnsafeBytes(of: v_source) { NSValue(bytes: $0.baseAddress!, objCType: "{Q=id}") }
    var out: NSNumberRawMixedV2 = NSNumberRawMixedV2(a: 0, b: 0)
    withUnsafeMutableBytes(of: &out) { v.getValue($0.baseAddress!, size: $0.count) }
    r.record("a", Int(out.a))
    r.record("b", String(out.b))
    r.record("size", MemoryLayout<NSNumberRawMixedV2>.size)
    r.record("objCType", String(cString: v.objCType))
}
