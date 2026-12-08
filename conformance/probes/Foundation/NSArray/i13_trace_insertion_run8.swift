// SPDX-License-Identifier: Apache-2.0
// I13: binary search for 5 with .insertionIndex on a run of eight fives: the index and the pairs the comparator received, in order.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// A search result, or nil when it is NSNotFound.
private func found(_ i: Int) -> Int? { i == NSNotFound ? nil : i }

func probe_Foundation_NSArray_i13_trace_insertion_run8(_ r: Recorder) {
    let a = nums([1,5,5,5,5,5,5,5,5,9])
    var calls: [[Int]] = []
    let i = a.index(of: 5, inSortedRange: NSRange(location: 0, length: 10), options: .insertionIndex, usingComparator: { x, y in
        let p = (x as! NSNumber).intValue
        let q = (y as! NSNumber).intValue
        calls.append([p, q])
        return p < q ? .orderedAscending : (p > q ? .orderedDescending : .orderedSame)
    })
    r.record("index", found(i))
    r.record("calls", calls)
}
