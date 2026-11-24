// SPDX-License-Identifier: Apache-2.0
// An index set works as a dictionary key by value.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_hashable_dictionary_key(_ r: Recorder) {
    var table: [IndexSet: String] = [:]
    table[IndexSet(integersIn: 0..<3)] = "first"
    table[[0, 1, 2]] = "second"
    r.record("count", table.count)
    r.record("value", table[IndexSet(integersIn: 0...2)])
}
