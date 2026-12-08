// SPDX-License-Identifier: Apache-2.0
// I13: binary search for 5 with .insertionIndex on [5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5] over (2, 7): the exact index.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// A search result, or nil when it is NSNotFound.
private func found(_ i: Int) -> Int? { i == NSNotFound ? nil : i }

func probe_Foundation_NSArray_i13_exact_insertion_len10_sub(_ r: Recorder) {
    let a = nums([5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5])
    var calls: [[Int]] = []
    let i = a.index(of: 5, inSortedRange: NSRange(location: 2, length: 7), options: .insertionIndex, usingComparator: { x, y in
        let p = (x as! NSNumber).intValue
        let q = (y as! NSNumber).intValue
        calls.append([p, q])
        return p < q ? .orderedAscending : (p > q ? .orderedDescending : .orderedSame)
    })
    r.record("index", found(i))
}
