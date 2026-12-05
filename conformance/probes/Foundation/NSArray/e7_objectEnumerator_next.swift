// SPDX-License-Identifier: Apache-2.0
// E7: objectEnumerator() on a, b, c: three nextObject() answers, then nil twice.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_e7_objectEnumerator_next(_ r: Recorder) {
    let e = strs(["a", "b", "c"]).objectEnumerator()
    r.record("answers", (0..<5).map { _ in e.nextObject() as? String })
    r.record("nil_after", e.nextObject() == nil)
}
