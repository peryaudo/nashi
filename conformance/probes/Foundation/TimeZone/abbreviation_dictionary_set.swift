// SPDX-License-Identifier: Apache-2.0
// U15: whether the setter replaces, merges, or is ignored.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_abbreviation_dictionary_set(_ r: Recorder) {
    let saved = TimeZone.abbreviationDictionary
    defer { TimeZone.abbreviationDictionary = saved }
    TimeZone.abbreviationDictionary = ["QQQ": "Asia/Tokyo"]
    r.record("readBack", TimeZone.abbreviationDictionary["QQQ"])
    r.record("keptPST", TimeZone.abbreviationDictionary["PST"])
    r.record("count", TimeZone.abbreviationDictionary.count)
    r.record("zoneQQQ", TimeZone(abbreviation: "QQQ")?.identifier)
    r.record("zonePST", TimeZone(abbreviation: "PST")?.identifier)
    r.record("classReadBack", NSTimeZone.abbreviationDictionary["QQQ"])
    r.record("classCount", NSTimeZone.abbreviationDictionary.count)
    r.record("classZoneQQQ", NSTimeZone(abbreviation: "QQQ")?.name)
}
