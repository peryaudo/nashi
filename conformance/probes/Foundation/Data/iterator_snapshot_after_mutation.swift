// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether an iterator made before a write gives the old bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_iterator_snapshot_after_mutation(_ r: Recorder) {
    var d = Data([1, 2, 3])
    var it = d.makeIterator()
    d[0] = 9
    d[2] = 9
    var seen: [UInt8] = []
    while let b = it.next() { seen.append(b) }
    r.record("seen", seen)
}
