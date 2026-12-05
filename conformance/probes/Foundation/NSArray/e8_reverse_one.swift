// SPDX-License-Identifier: Apache-2.0
// E8: reverseObjectEnumerator() of one element: the answers of nextObject().
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_e8_reverse_one(_ r: Recorder) {
    let e = strs(["a"]).reverseObjectEnumerator()
    r.record("answers", (0..<2).map { _ in e.nextObject() as? String })
}
