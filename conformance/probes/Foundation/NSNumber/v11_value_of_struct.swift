// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct NSNumberRawPairV11 {
    var a: Int32
    var b: Int32
}

func probe_Foundation_NSNumber_v11_value_of_struct(_ r: Recorder) {
    let v_source: NSNumberRawPairV11 = NSNumberRawPairV11(a: 7, b: -9)
    let v = withUnsafeBytes(of: v_source) { NSValue(bytes: $0.baseAddress!, objCType: "{P=ii}") }
    let back = v.value(of: NSNumberRawPairV11.self)
    r.record("fields", back.map { [Int($0.a), Int($0.b)] })
}
