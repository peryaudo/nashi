// SPDX-License-Identifier: Apache-2.0
// E8: makeIterator() of an empty dictionary: whether the first next() is nil.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_e8_iterator_empty(_ r: Recorder) {
    let it = NSDictionary().makeIterator()
    r.record("first_nil", it.next() == nil)
}
