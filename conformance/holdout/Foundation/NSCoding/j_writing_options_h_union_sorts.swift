// SPDX-License-Identifier: Apache-2.0
// An empty WritingOptions joined with one rebuilt from a raw value, given to data(withJSONObject:options:).
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_j_writing_options_h_union_sorts(_ r: Recorder) {
    let sorted = JSONSerialization.WritingOptions(rawValue: JSONSerialization.WritingOptions.sortedKeys.rawValue)
    let options = JSONSerialization.WritingOptions(rawValue: 0).union(sorted)
    r.record("raw", Int(options.rawValue))
    let object: [String: Int] = ["zulu": 9, "mike": 7, "kilo": 6, "yankee": 8]
    do {
        let data = try JSONSerialization.data(withJSONObject: object, options: options)
        r.record("json", String(decoding: data, as: UTF8.self))
    } catch {
        r.record("threw", true)
    }
}
