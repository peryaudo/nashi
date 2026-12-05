// SPDX-License-Identifier: Apache-2.0
// O2: [.firstEqual, .insertionIndex].rawValue against the sum of the two.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_o2_union_raw(_ r: Recorder) {
    let o: NSBinarySearchingOptions = [.firstEqual, .insertionIndex]
    r.record("equal_sum", o.rawValue == NSBinarySearchingOptions.firstEqual.rawValue + NSBinarySearchingOptions.insertionIndex.rawValue)
}
