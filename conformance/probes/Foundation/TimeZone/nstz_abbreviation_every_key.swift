// SPDX-License-Identifier: Apache-2.0
// U5: every key of the dictionary.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_abbreviation_every_key(_ r: Recorder) {
    for key in NSTimeZone.abbreviationDictionary.keys.sorted() {
        r.record(key, NSTimeZone(abbreviation: key)?.name)
    }
}
