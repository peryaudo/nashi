// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the encoded form of an empty index set.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_codable_json_encoding_empty(_ r: Recorder) {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    let data = try? encoder.encode(IndexSet())
    r.record("json", data.flatMap { String(data: $0, encoding: .utf8) })
}
