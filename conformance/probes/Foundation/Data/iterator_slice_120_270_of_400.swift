// SPDX-License-Identifier: Apache-2.0
// Interaction: iterating the slice 120..<270 of 400 bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_iterator_slice_120_270_of_400(_ r: Recorder) {
    let d = Data((0..<400).map { UInt8($0 % 256) })
    var it = d[120..<270].makeIterator()
    var seen: [UInt8] = []
    while let b = it.next() { seen.append(b) }
    r.record("count", seen.count)
    r.record("first", Int(seen[0]))
    r.record("last", Int(seen[seen.count - 1]))
}
