// SPDX-License-Identifier: Apache-2.0
// K11: indexesOfObjects(passingTest:) bound to a constant of type IndexSet: its members.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// The members of an index set in ascending order.
private func members(_ s: IndexSet) -> [Int] { Array(s) }

func probe_Foundation_NSArray_k11_indexesOfObjects_type(_ r: Recorder) {
    let x: IndexSet = strs(["a", "b"]).indexesOfObjects(passingTest: { _, i, _ in i == 1 })
    r.record("members", members(x))
}
