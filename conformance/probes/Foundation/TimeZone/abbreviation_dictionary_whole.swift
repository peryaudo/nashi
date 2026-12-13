// SPDX-License-Identifier: Apache-2.0
// U14: the dictionary.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_abbreviation_dictionary_whole(_ r: Recorder) {
    r.record("dictionary", TimeZone.abbreviationDictionary)
    r.record("count", TimeZone.abbreviationDictionary.count)
}
