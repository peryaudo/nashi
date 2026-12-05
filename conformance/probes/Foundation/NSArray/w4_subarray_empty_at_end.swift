// SPDX-License-Identifier: Apache-2.0
// W4: subarray(with:) with the empty range at the end, (5, 0), on five elements: the count. May end the process.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_w4_subarray_empty_at_end(_ r: Recorder) {
    r.record("count", strs(["a", "b", "c", "d", "e"]).subarray(with: NSRange(location: 5, length: 0)).count)
}
