// SPDX-License-Identifier: Apache-2.0
// Not stated in the documentation: JSON encoding of an IndexSet holding 9 and -2 (sorted keys), and the iteration order.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_codable_encode_set_holding_negative_two_and_9(_ r: Recorder) {
    var set: IndexSet = IndexSet(integer: 9)
    set.formUnion(IndexSet(integer: -2))
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    let data = try? encoder.encode(set)
    r.record("json", data.flatMap { String(data: $0, encoding: .utf8) })
    r.record("members", Array(set))
}
