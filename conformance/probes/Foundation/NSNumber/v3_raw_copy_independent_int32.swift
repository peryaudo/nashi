// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v3_raw_copy_independent_int32(_ r: Recorder) {
    var source: Int32 = 41
    let v = withUnsafeBytes(of: &source) { NSValue(bytes: $0.baseAddress!, objCType: "i") }
    source = 99
    var out: Int32 = 0
    withUnsafeMutableBytes(of: &out) { v.getValue($0.baseAddress!, size: $0.count) }
    r.record("value", String(out))
    r.record("source", String(source))
}
