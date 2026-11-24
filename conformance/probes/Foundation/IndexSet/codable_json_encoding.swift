// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the encoded form of an index set.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_codable_json_encoding(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    let data = try? encoder.encode(s)
    r.record("json", data.flatMap { String(data: $0, encoding: .utf8) })
}
