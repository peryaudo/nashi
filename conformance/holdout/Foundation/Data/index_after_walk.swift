// SPDX-License-Identifier: Apache-2.0
// Walking a slice with index(after:) visits every byte once.
import Foundation
import ProbeKit

func probe_Foundation_Data_index_after_walk(_ r: Recorder) {
    let d = Data([9, 8, 7, 6, 5, 4])
    let s = d[1..<5]
    var seen: [UInt8] = []
    var i = s.startIndex
    while i != s.endIndex {
        seen.append(s[i])
        i = s.index(after: i)
    }
    r.record("seen", seen)
}
