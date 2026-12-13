// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_dictionary_setter(_ r: Recorder) {
    let saved = TimeZone.abbreviationDictionary
    defer { TimeZone.abbreviationDictionary = saved }
    TimeZone.abbreviationDictionary = ["PST": "Europe/Paris", "XAB": "Mars/Olympus"]
    r.record("zonePST", TimeZone(abbreviation: "PST")?.identifier)
    r.record("zoneUnknown", TimeZone(abbreviation: "XAB")?.identifier)
    r.record("zoneJST", TimeZone(abbreviation: "JST")?.identifier)
    r.record("classPST", NSTimeZone(abbreviation: "PST")?.name)
    r.record("count", TimeZone.abbreviationDictionary.count)
}
