// SPDX-License-Identifier: Apache-2.0
// init(rawValue:) keeps every bit.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r8_matching_options_raw_roundtrip(_ r: Recorder) {
    let v = NSRegularExpression.MatchingOptions(rawValue: 0x8000_0005)
    r.record("raw", v.rawValue)
    r.record("max", NSRegularExpression.MatchingOptions(rawValue: UInt.max).rawValue == UInt.max)
}
