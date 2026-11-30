// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v1_raw_round_trip_double(_ r: Recorder) {
    let v_source: Double = 1.5
    let v = withUnsafeBytes(of: v_source) { NSValue(bytes: $0.baseAddress!, objCType: "d") }
    var out: Double = 0
    withUnsafeMutableBytes(of: &out) { v.getValue($0.baseAddress!, size: $0.count) }
    r.record("value", String(out))
    r.record("objCType", String(cString: v.objCType))
}
