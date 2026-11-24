// SPDX-License-Identifier: Apache-2.0
// The iterator of a slice gives only the slice's bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_iterator_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6])
    var it = d[2..<5].makeIterator()
    var seen: [UInt8] = []
    while let b = it.next() { seen.append(b) }
    r.record("seen", seen)
}
