// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k3_raw_widthInsensitive(_ r: Recorder) {
    let v: NSString.CompareOptions = .widthInsensitive
    r.record("rawValue", Int(v.rawValue))
    r.record("init_rawValue_round_trip", NSString.CompareOptions(rawValue: v.rawValue) == v)
}
