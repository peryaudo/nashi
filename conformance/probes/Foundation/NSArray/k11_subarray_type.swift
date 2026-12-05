// SPDX-License-Identifier: Apache-2.0
// K11: subarray(with:) bound to a constant of type [Any]: its count.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_k11_subarray_type(_ r: Recorder) {
    let x: [Any] = strs(["a", "b"]).subarray(with: NSRange(location: 0, length: 1))
    r.record("count", x.count)
}
