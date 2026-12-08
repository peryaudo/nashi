// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the order of the encoded keys without sortedKeys.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_codable_json_key_order(_ r: Recorder) {
    let s: IndexSet = [2, 3, 9]
    let data = try? JSONEncoder().encode(s)
    r.record("json", data.flatMap { String(data: $0, encoding: .utf8) })
}
