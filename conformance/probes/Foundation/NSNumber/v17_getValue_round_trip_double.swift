// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v17_getValue_round_trip_double(_ r: Recorder) {
    let source: Double = 1.5
    let v = withUnsafeBytes(of: source) { NSValue(bytes: $0.baseAddress!, objCType: "d") }
    var out: Double = 0
    withUnsafeMutableBytes(of: &out) { v.getValue($0.baseAddress!) }
    r.record("value", String(out))
}
