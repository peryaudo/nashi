// SPDX-License-Identifier: Apache-2.0
// U4: every key of the dictionary.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_init_abbreviation_every_key(_ r: Recorder) {
    let dictionary = TimeZone.abbreviationDictionary
    for key in dictionary.keys.sorted() {
        r.record(key, TimeZone(abbreviation: key)?.identifier)
    }
}
