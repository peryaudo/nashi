// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_NSTimeZone_abbreviationDictionary(_ r: Recorder) {
    let f: ([String: String]) -> [String: String] = { NSTimeZone.abbreviationDictionary = $0; return NSTimeZone.abbreviationDictionary }
    _ = f
    r.record("compiled", true)
}
