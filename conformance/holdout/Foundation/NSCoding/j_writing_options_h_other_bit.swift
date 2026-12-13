// SPDX-License-Identifier: Apache-2.0
// WritingOptions keeps a high bit that no constant names, on its own.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_j_writing_options_h_other_bit(_ r: Recorder) {
    let options = JSONSerialization.WritingOptions(rawValue: 1 << 30)
    r.record("raw", Int(options.rawValue))
    r.record("containsSortedKeys", options.contains(.sortedKeys))
}
