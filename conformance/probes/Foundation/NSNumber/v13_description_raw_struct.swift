// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct NSNumberRawPairV13 {
    var a: Int32
    var b: Int32
}

func probe_Foundation_NSNumber_v13_description_raw_struct(_ r: Recorder) {
    let v_source: NSNumberRawPairV13 = NSNumberRawPairV13(a: 7, b: -9)
    let v = withUnsafeBytes(of: v_source) { NSValue(bytes: $0.baseAddress!, objCType: "{P=ii}") }
    r.record("description", v.description)
    r.record("debugDescription", v.debugDescription)
}
