// SPDX-License-Identifier: Apache-2.0
// Interaction: walking back from endIndex with index(before:) reverses the bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_index_before_walk(_ r: Recorder) {
    let d = Data([1, 2, 3, 4])
    var seen: [UInt8] = []
    var i = d.endIndex
    while i != d.startIndex {
        i = d.index(before: i)
        seen.append(d[i])
    }
    r.record("seen", seen)
}
