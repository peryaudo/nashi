// SPDX-License-Identifier: Apache-2.0
// O1: the raw values of firstEqual, lastEqual and insertionIndex, whether they differ, and whether each is a single bit.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_o1_raw_values(_ r: Recorder) {
    let raws = [NSBinarySearchingOptions.firstEqual.rawValue, NSBinarySearchingOptions.lastEqual.rawValue, NSBinarySearchingOptions.insertionIndex.rawValue]
    r.record("raw", raws.map { Int($0) })
    r.record("distinct", Set(raws).count == 3)
    r.record("single_bit", raws.map { $0.nonzeroBitCount == 1 })
}
