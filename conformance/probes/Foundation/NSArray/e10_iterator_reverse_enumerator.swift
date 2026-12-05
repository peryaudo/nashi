// SPDX-License-Identifier: Apache-2.0
// E10: NSFastEnumerationIterator(a.reverseObjectEnumerator()): the answers.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_e10_iterator_reverse_enumerator(_ r: Recorder) {
    var it = NSFastEnumerationIterator(strs(["a", "b", "c"]).reverseObjectEnumerator())
    r.record("answers", (0..<4).map { _ in it.next() as? String })
}
