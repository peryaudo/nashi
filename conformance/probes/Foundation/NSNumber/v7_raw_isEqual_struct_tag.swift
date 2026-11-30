// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct NSNumberRawPairV7 {
    var a: Int32
    var b: Int32
}

func probe_Foundation_NSNumber_v7_raw_isEqual_struct_tag(_ r: Recorder) {
    let a_source: NSNumberRawPairV7 = NSNumberRawPairV7(a: 1, b: 2)
    let a = withUnsafeBytes(of: a_source) { NSValue(bytes: $0.baseAddress!, objCType: "{P=ii}") }
    let b_source: NSNumberRawPairV7 = NSNumberRawPairV7(a: 1, b: 2)
    let b = withUnsafeBytes(of: b_source) { NSValue(bytes: $0.baseAddress!, objCType: "{R=ii}") }
    r.record("isEqual", a.isEqual(to: b))
}
