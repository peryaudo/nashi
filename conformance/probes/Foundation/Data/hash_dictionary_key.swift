// SPDX-License-Identifier: Apache-2.0
// Interaction: a Data as a dictionary key, looked up through an equal slice.
import Foundation
import ProbeKit

func probe_Foundation_Data_hash_dictionary_key(_ r: Recorder) {
    let d = Data([0, 5, 6])
    let table: [Data: String] = [Data([5, 6]): "found"]
    r.record("value", table[d[1...]])
}
