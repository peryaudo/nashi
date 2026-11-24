// SPDX-License-Identifier: Apache-2.0
// The iterator gives the bytes one by one, then nil.
import Foundation
import ProbeKit

func probe_Foundation_Data_iterator_basic(_ r: Recorder) {
    var it = Data([1, 2, 3]).makeIterator()
    var seen: [UInt8] = []
    while let b = it.next() { seen.append(b) }
    r.record("seen", seen)
}
