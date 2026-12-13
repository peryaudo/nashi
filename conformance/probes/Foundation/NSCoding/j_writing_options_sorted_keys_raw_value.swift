// SPDX-License-Identifier: Apache-2.0
// The number behind WritingOptions.sortedKeys.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_j_writing_options_sorted_keys_raw_value(_ r: Recorder) {
    r.record("raw", Int(JSONSerialization.WritingOptions.sortedKeys.rawValue))
}
