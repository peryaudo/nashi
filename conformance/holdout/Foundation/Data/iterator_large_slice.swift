// SPDX-License-Identifier: Apache-2.0
// The iterator of a slice of a 300-byte buffer.
import Foundation
import ProbeKit

func probe_Foundation_Data_iterator_large_slice(_ r: Recorder) {
    let d = Data((0..<300).map { UInt8($0 % 256) })
    var it = d[130..<230].makeIterator()
    var seen: [UInt8] = []
    while let b = it.next() { seen.append(b) }
    r.record("count", seen.count)
    r.record("first", seen[0])
    r.record("last", seen[99])
}
