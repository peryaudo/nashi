// SPDX-License-Identifier: Apache-2.0
// Boundary: the iterator of an empty Data gives nil at once.
import Foundation
import ProbeKit

func probe_Foundation_Data_iterator_empty(_ r: Recorder) {
    var it = Data().makeIterator()
    r.record("firstIsNil", it.next() == nil)
}
