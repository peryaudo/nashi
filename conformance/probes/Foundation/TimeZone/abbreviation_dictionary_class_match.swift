// SPDX-License-Identifier: Apache-2.0
// U14: the class dictionary.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_abbreviation_dictionary_class_match(_ r: Recorder) {
    r.record("same", NSTimeZone.abbreviationDictionary == TimeZone.abbreviationDictionary)
}
