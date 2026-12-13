// SPDX-License-Identifier: Apache-2.0
// U15: setting through the class.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_abbreviation_dictionary_set_through_class(_ r: Recorder) {
    let saved = NSTimeZone.abbreviationDictionary
    defer { NSTimeZone.abbreviationDictionary = saved }
    NSTimeZone.abbreviationDictionary = ["QQR": "Europe/London"]
    r.record("classReadBack", NSTimeZone.abbreviationDictionary["QQR"])
    r.record("classCount", NSTimeZone.abbreviationDictionary.count)
    r.record("structReadBack", TimeZone.abbreviationDictionary["QQR"])
    r.record("structZone", TimeZone(abbreviation: "QQR")?.identifier)
    r.record("classZone", NSTimeZone(abbreviation: "QQR")?.name)
}
