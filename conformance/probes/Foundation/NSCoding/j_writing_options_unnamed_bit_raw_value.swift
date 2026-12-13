// SPDX-License-Identifier: Apache-2.0
// WritingOptions keeps a bit that no constant names beside the sortedKeys bit.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_j_writing_options_unnamed_bit_raw_value(_ r: Recorder) {
    let sorted = JSONSerialization.WritingOptions.sortedKeys.rawValue
    let options = JSONSerialization.WritingOptions(rawValue: sorted | (1 << 20))
    r.record("raw", Int(options.rawValue))
    r.record("containsSortedKeys", options.contains(.sortedKeys))
}
