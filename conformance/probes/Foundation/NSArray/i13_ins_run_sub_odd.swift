// SPDX-License-Identifier: Apache-2.0
// I13: binary search for 5 in [1, 3, 5, 5, 5, 5, 5, 7, 9], range (2, 5), options .insertionIndex: the index.
import Foundation
import ProbeKit

/// Orders two NSNumber elements by intValue, ascending.
private func byInt(_ x: Any, _ y: Any) -> ComparisonResult {
    let a = (x as! NSNumber).intValue
    let b = (y as! NSNumber).intValue
    return a < b ? .orderedAscending : (a > b ? .orderedDescending : .orderedSame)
}

func probe_Foundation_NSArray_i13_ins_run_sub_odd(_ r: Recorder) {
    let a = NSArray(array: [1, 3, 5, 5, 5, 5, 5, 7, 9])
    let i = a.index(of: 5, inSortedRange: NSRange(location: 2, length: 5), options: .insertionIndex, usingComparator: byInt)
    r.record("not_found", i == NSNotFound)
    r.record("index", i == NSNotFound ? nil : i)
}
