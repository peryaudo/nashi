// SPDX-License-Identifier: Apache-2.0
// The iterator of one byte.
import Foundation
import ProbeKit

func probe_Foundation_Data_iterator_single(_ r: Recorder) {
    var it = Data([42]).makeIterator()
    r.record("first", it.next())
    r.record("secondIsNil", it.next() == nil)
}
