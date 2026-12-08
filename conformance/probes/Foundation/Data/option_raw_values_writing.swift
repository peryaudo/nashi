// SPDX-License-Identifier: Apache-2.0
// Unspecified (N9): the raw values of the writing options this area uses.
import Foundation
import ProbeKit

func probe_Foundation_Data_option_raw_values_writing(_ r: Recorder) {
    r.record("atomic", Int(Data.WritingOptions.atomic.rawValue))
    r.record("withoutOverwriting", Int(Data.WritingOptions.withoutOverwriting.rawValue))
}
