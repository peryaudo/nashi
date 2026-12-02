// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v17_getValue_round_trip_int32(_ r: Recorder) {
    let source: Int32 = -123456
    let v = withUnsafeBytes(of: source) { NSValue(bytes: $0.baseAddress!, objCType: "i") }
    var out: Int32 = 0
    withUnsafeMutableBytes(of: &out) { v.getValue($0.baseAddress!) }
    r.record("value", String(out))
}
