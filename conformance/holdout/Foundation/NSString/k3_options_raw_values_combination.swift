// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k3_options_raw_values_combination(_ r: Recorder) {
    let a: NSString.CompareOptions = NSString.CompareOptions.numeric
    let b: String.CompareOptions = a
    r.record("one_type", a == b)
    let three: NSString.CompareOptions = [.literal, .numeric, .anchored]
    r.record("combination_raw", Int(three.rawValue))
    r.record("combination_is_or", three.rawValue == NSString.CompareOptions.literal.rawValue | NSString.CompareOptions.numeric.rawValue | NSString.CompareOptions.anchored.rawValue)
    r.record("init_rawValue_round_trip", [NSString.CompareOptions(rawValue: three.rawValue) == three])
}
