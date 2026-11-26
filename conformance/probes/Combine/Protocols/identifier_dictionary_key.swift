// SPDX-License-Identifier: Apache-2.0
// Identifiers as dictionary keys find the object they were made from.
import Combine
import ProbeKit

func probe_Combine_Protocols_identifier_dictionary_key(_ r: Recorder) {
    final class Box {}
    let a = Box()
    let b = Box()
    var table: [CombineIdentifier: String] = [:]
    table[CombineIdentifier(a)] = "a"
    table[CombineIdentifier(b)] = "b"
    table[CombineIdentifier(a)] = "a again"
    r.record("count", table.count)
    r.record("a", table[CombineIdentifier(a)])
    r.record("b", table[CombineIdentifier(b)])
}
