// SPDX-License-Identifier: Apache-2.0
// Unspecified (N9): the raw values of the search options, recorded whole.
import Foundation
import ProbeKit

func probe_Foundation_Data_option_raw_values_search(_ r: Recorder) {
    r.record("backwards", Int(Data.SearchOptions.backwards.rawValue))
    r.record("anchored", Int(Data.SearchOptions.anchored.rawValue))
}
