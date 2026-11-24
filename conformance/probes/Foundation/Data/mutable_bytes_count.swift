// SPDX-License-Identifier: Apache-2.0
// Boundary: the mutable raw span has as many bytes as the data, also when it is empty.
import Foundation
import ProbeKit

func probe_Foundation_Data_mutable_bytes_count(_ r: Recorder) {
    var d = Data([1, 2, 3, 4, 5])
    var e = Data()
    var counts: [Int] = []
    do {
        let s = d.mutableBytes
        counts.append(s.byteCount)
    }
    do {
        let s = e.mutableBytes
        counts.append(s.byteCount)
    }
    r.record("byteCounts", counts)
}
