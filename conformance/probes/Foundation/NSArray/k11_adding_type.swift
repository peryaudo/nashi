// SPDX-License-Identifier: Apache-2.0
// K11: adding(_:) bound to a constant of type [Any]: its count.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_k11_adding_type(_ r: Recorder) {
    let x: [Any] = strs(["a"]).adding("b")
    r.record("count", x.count)
}
