// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct NSNumberRawTripleV7 {
    var a: Int16
    var b: Int16
    var c: Int16
}

func probe_Foundation_NSNumber_v7_raw_isEqual_struct_tag_other(_ r: Recorder) {
    let a_source: NSNumberRawTripleV7 = NSNumberRawTripleV7(a: 1, b: 2, c: 3)
    let a = withUnsafeBytes(of: a_source) { NSValue(bytes: $0.baseAddress!, objCType: "{A=sss}") }
    let b_source: NSNumberRawTripleV7 = NSNumberRawTripleV7(a: 1, b: 2, c: 3)
    let b = withUnsafeBytes(of: b_source) { NSValue(bytes: $0.baseAddress!, objCType: "{B=sss}") }
    r.record("isEqual", a.isEqual(to: b))
}
