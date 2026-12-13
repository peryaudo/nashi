// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_abbreviationDictionary(_ r: Recorder) {
    let f: ([String: String]) -> [String: String] = { TimeZone.abbreviationDictionary = $0; return TimeZone.abbreviationDictionary }
    _ = f
    r.record("compiled", true)
}
