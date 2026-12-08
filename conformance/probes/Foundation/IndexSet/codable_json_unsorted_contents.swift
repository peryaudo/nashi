// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the encoded form without sortedKeys, apart from key order.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_codable_json_unsorted_contents(_ r: Recorder) {
    let s: IndexSet = [5, 6, 20]
    let data = try? JSONEncoder().encode(s)
    r.record("byteCount", data.map { $0.count })
    let object = data.flatMap { try? JSONDecoder().decode([String: [[String: Int]]].self, from: $0) }
    r.record("topKeys", object.map { $0.keys.sorted() })
    r.record("ranges", object?["indexes"].map { list in
        list.map { range in range.keys.sorted().map { "\($0)=\(range[$0] ?? -1)" } }
    })
}
