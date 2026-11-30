// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v3_raw_copy_independent_double(_ r: Recorder) {
    var source: Double = 0.25
    let v = withUnsafeBytes(of: &source) { NSValue(bytes: $0.baseAddress!, objCType: "d") }
    source = -8.0
    var out: Double = 0
    withUnsafeMutableBytes(of: &out) { v.getValue($0.baseAddress!, size: $0.count) }
    r.record("value", String(out))
    r.record("source", String(source))
}
