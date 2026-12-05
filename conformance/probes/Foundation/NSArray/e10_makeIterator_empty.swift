// SPDX-License-Identifier: Apache-2.0
// E10: makeIterator() on an empty array: next() nil at once.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_e10_makeIterator_empty(_ r: Recorder) {
    var it = NSArray().makeIterator()
    r.record("is_nil", it.next() == nil)
}
