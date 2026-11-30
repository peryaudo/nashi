// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct NSNumberRawPairV5 {
    var a: Int32
    var b: Int32
}

func probe_Foundation_NSNumber_v5_getValue_deprecated_matches_size_struct(_ r: Recorder) {
    let v_source: NSNumberRawPairV5 = NSNumberRawPairV5(a: 7, b: -9)
    let v = withUnsafeBytes(of: v_source) { NSValue(bytes: $0.baseAddress!, objCType: "{P=ii}") }
    var plain = NSNumberRawPairV5(a: 0, b: 0)
    withUnsafeMutableBytes(of: &plain) { v.getValue($0.baseAddress!) }
    var sized: NSNumberRawPairV5 = NSNumberRawPairV5(a: 0, b: 0)
    withUnsafeMutableBytes(of: &sized) { v.getValue($0.baseAddress!, size: $0.count) }
    r.record("plain", [Int(plain.a), Int(plain.b)])
    r.record("sized", [Int(sized.a), Int(sized.b)])
}
