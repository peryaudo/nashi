// SPDX-License-Identifier: Apache-2.0
// Walking a slice backwards.
import Foundation
import ProbeKit

func probe_Foundation_Data_index_before_walk_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6])
    let s = d[3...]
    var seen: [UInt8] = []
    var i = s.endIndex
    while i != s.startIndex {
        i = s.index(before: i)
        seen.append(s[i])
    }
    r.record("seen", seen)
}
