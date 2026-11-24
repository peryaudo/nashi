// SPDX-License-Identifier: Apache-2.0
// Boundary: an exhausted iterator keeps giving nil.
import Foundation
import ProbeKit

func probe_Foundation_Data_iterator_exhausted_stays_nil(_ r: Recorder) {
    var it = Data([1]).makeIterator()
    _ = it.next()
    r.record("second", it.next() == nil)
    r.record("third", it.next() == nil)
}
