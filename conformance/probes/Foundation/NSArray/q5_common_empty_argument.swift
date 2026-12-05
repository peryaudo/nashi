// SPDX-License-Identifier: Apache-2.0
// Q5: firstObjectCommon(with:) with an empty array: whether nil.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_q5_common_empty_argument(_ r: Recorder) {
    r.record("is_nil", strs(["a", "b", "c"]).firstObjectCommon(with: []) == nil)
}
