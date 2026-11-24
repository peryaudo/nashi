// SPDX-License-Identifier: Apache-2.0
// An iterator made before an append: the bytes it gives.
import Foundation
import ProbeKit

func probe_Foundation_Data_iterator_snapshot_after_append(_ r: Recorder) {
    var d = Data([1, 2])
    var it = d.makeIterator()
    d.append(Data([3, 4]))
    var seen: [UInt8] = []
    while let b = it.next() { seen.append(b) }
    r.record("seen", seen)
}
