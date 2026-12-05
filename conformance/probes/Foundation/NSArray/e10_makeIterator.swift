// SPDX-License-Identifier: Apache-2.0
// E10: makeIterator() on a, b, c: three next() answers, then nil twice.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_e10_makeIterator(_ r: Recorder) {
    var it = strs(["a", "b", "c"]).makeIterator()
    r.record("answers", (0..<5).map { _ in it.next() as? String })
}
