// SPDX-License-Identifier: Apache-2.0
// Decoding an encoded index set gives an equal set.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_codable_round_trip(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let data = try? JSONEncoder().encode(s)
    let back = data.flatMap { try? JSONDecoder().decode(IndexSet.self, from: $0) }
    r.record("equal", back == s)
    r.record("members", back.map { Array($0) })
}
