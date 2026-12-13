// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_dictionary_entries(_ r: Recorder) {
    let dictionary = TimeZone.abbreviationDictionary
    for key in ["CDT", "HST", "MSK", "NZST", "SGT", "WET", "XYZ"] {
        r.record(key, dictionary[key])
        r.record("class.\(key)", NSTimeZone.abbreviationDictionary[key])
    }
}
