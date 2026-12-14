// SPDX-License-Identifier: Apache-2.0
// Observe the default JSON encoding independently of object key order.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_codable_json_default_encoding(_ r: Recorder) {
    let set: IndexSet = [2, 3, 9]
    let data = try? JSONEncoder().encode(set)
    let object = data.flatMap { try? JSONDecoder().decode([String: [[String: Int]]].self, from: $0) }
    r.record("byteCount", data.map { $0.count })
    r.record("topKeys", object.map { $0.keys.sorted() })
    r.record("ranges", object?["indexes"].map { ranges in
        ranges.map { range in
            range.keys.sorted().map { key in "\(key)=\(range[key] ?? -1)" }
        }
    })
}
