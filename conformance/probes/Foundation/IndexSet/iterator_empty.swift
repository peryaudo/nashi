// SPDX-License-Identifier: Apache-2.0
// The iterator of an empty set ends at once and stays ended.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_iterator_empty(_ r: Recorder) {
    var it = IndexSet().makeIterator()
    r.record("first", it.next())
    r.record("second", it.next())
}
