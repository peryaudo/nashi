// SPDX-License-Identifier: Apache-2.0
// E8: reverseObjectEnumerator() on a, b, c: the answers of nextObject(), then nil twice.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_e8_reverse_next(_ r: Recorder) {
    let e = strs(["a", "b", "c"]).reverseObjectEnumerator()
    r.record("answers", (0..<5).map { _ in e.nextObject() as? String })
}
