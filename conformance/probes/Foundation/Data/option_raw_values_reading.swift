// SPDX-License-Identifier: Apache-2.0
// Unspecified (N9): the raw values of the reading options, recorded whole.
import Foundation
import ProbeKit

func probe_Foundation_Data_option_raw_values_reading(_ r: Recorder) {
    r.record("mappedIfSafe", Int(Data.ReadingOptions.mappedIfSafe.rawValue))
    r.record("uncached", Int(Data.ReadingOptions.uncached.rawValue))
    r.record("alwaysMapped", Int(Data.ReadingOptions.alwaysMapped.rawValue))
}
