// SPDX-License-Identifier: Apache-2.0
// I10: indexesOfObjects(options: .concurrent, passingTest:) on 1 to 50 with the test even: the set.
import Foundation
import ProbeKit

/// The members of an index set in ascending order.
private func members(_ s: IndexSet) -> [Int] { Array(s) }

func probe_Foundation_NSArray_i10_options_concurrent(_ r: Recorder) {
    let a = NSArray(array: Array(1...50))
    r.record("members", members(a.indexesOfObjects(options: .concurrent, passingTest: { x, _, _ in (x as! NSNumber).intValue % 2 == 0 })))
}
