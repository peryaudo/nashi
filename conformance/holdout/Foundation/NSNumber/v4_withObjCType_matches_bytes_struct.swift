// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct NSNumberRawPairV4 {
    var a: Int32
    var b: Int32
}

func probe_Foundation_NSNumber_v4_withObjCType_matches_bytes_struct(_ r: Recorder) {
    let x = NSNumberRawPairV4(a: 3, b: 4)
    let a = withUnsafeBytes(of: x) { NSValue(bytes: $0.baseAddress!, objCType: "{P=ii}") }
    let b = withUnsafeBytes(of: x) { NSValue($0.baseAddress!, withObjCType: "{P=ii}") }
    var outB: NSNumberRawPairV4 = NSNumberRawPairV4(a: 0, b: 0)
    withUnsafeMutableBytes(of: &outB) { b.getValue($0.baseAddress!, size: $0.count) }
    r.record("isEqual", a.isEqual(to: b))
    r.record("fieldsB", [Int(outB.a), Int(outB.b)])
    r.record("objCTypeB", String(cString: b.objCType))
}
