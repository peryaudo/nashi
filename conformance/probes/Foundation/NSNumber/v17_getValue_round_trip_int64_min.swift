// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v17_getValue_round_trip_int64_min(_ r: Recorder) {
    let source: Int64 = Int64.min
    let v = withUnsafeBytes(of: source) { NSValue(bytes: $0.baseAddress!, objCType: "q") }
    var out: Int64 = 0
    withUnsafeMutableBytes(of: &out) { v.getValue($0.baseAddress!) }
    r.record("value", String(out))
}
