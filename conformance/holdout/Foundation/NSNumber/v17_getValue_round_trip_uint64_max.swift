// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v17_getValue_round_trip_uint64_max(_ r: Recorder) {
    let source: UInt64 = UInt64.max
    let v = withUnsafeBytes(of: source) { NSValue(bytes: $0.baseAddress!, objCType: "Q") }
    var out: UInt64 = 0
    withUnsafeMutableBytes(of: &out) { v.getValue($0.baseAddress!) }
    r.record("value", String(out))
}
