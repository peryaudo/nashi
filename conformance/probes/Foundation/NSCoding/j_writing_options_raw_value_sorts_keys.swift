// SPDX-License-Identifier: Apache-2.0
// Options rebuilt from the raw value of sortedKeys, given to data(withJSONObject:options:).
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_j_writing_options_raw_value_sorts_keys(_ r: Recorder) {
    let options = JSONSerialization.WritingOptions(rawValue: JSONSerialization.WritingOptions.sortedKeys.rawValue)
    let object: [String: Int] = ["delta": 4, "alpha": 1, "echo": 5, "charlie": 3, "bravo": 2]
    do {
        let data = try JSONSerialization.data(withJSONObject: object, options: options)
        r.record("json", String(decoding: data, as: UTF8.self))
    } catch {
        r.record("threw", true)
    }
}
