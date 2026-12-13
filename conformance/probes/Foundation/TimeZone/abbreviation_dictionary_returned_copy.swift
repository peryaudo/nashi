// SPDX-License-Identifier: Apache-2.0
// U15: changing a returned dictionary.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_abbreviation_dictionary_returned_copy(_ r: Recorder) {
    var copy = TimeZone.abbreviationDictionary
    copy["QQQ"] = "Asia/Tokyo"
    r.record("readBack", TimeZone.abbreviationDictionary["QQQ"])
    r.record("zone", TimeZone(abbreviation: "QQQ")?.identifier)
}
