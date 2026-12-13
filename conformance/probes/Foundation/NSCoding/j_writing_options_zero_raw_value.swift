// SPDX-License-Identifier: Apache-2.0
// WritingOptions made from zero: its raw value and whether it is the empty set.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_j_writing_options_zero_raw_value(_ r: Recorder) {
    let options = JSONSerialization.WritingOptions(rawValue: 0)
    r.record("raw", Int(options.rawValue))
    r.record("equalsEmpty", options == [])
}
