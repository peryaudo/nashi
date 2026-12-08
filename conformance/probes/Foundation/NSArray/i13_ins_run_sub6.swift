// SPDX-License-Identifier: Apache-2.0
// I13: binary search for 5 in [1, 5, 5, 5, 5, 5, 5, 9], range (1, 6), options .insertionIndex: the index.
import Foundation
import ProbeKit

/// Orders two NSNumber elements by intValue, ascending.
private func byInt(_ x: Any, _ y: Any) -> ComparisonResult {
    let a = (x as! NSNumber).intValue
    let b = (y as! NSNumber).intValue
    return a < b ? .orderedAscending : (a > b ? .orderedDescending : .orderedSame)
}

func probe_Foundation_NSArray_i13_ins_run_sub6(_ r: Recorder) {
    let a = NSArray(array: [1, 5, 5, 5, 5, 5, 5, 9])
    let i = a.index(of: 5, inSortedRange: NSRange(location: 1, length: 6), options: .insertionIndex, usingComparator: byInt)
    r.record("not_found", i == NSNotFound)
    r.record("index", i == NSNotFound ? nil : i)
}
