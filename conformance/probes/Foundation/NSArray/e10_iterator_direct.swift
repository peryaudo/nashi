// SPDX-License-Identifier: Apache-2.0
// E10: NSFastEnumerationIterator(a) made directly: three next() answers and nil.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_e10_iterator_direct(_ r: Recorder) {
    var it = NSFastEnumerationIterator(strs(["a", "b", "c"]))
    r.record("answers", (0..<4).map { _ in it.next() as? String })
}
