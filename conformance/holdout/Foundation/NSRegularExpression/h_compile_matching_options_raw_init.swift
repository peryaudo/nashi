// SPDX-License-Identifier: Apache-2.0
// Compile: NSRegularExpression.MatchingOptions from a raw value.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_compile_matching_options_raw_init(_ r: Recorder) {
    let value = NSRegularExpression.MatchingOptions(rawValue: 3)
    let raw = value.rawValue
    _ = raw
    r.record("compiled", true)
}
