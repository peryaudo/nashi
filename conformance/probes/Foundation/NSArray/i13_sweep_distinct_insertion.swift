// SPDX-License-Identifier: Apache-2.0
// I12/I13 (N14): binary search over distinct numbers 0, 2, 4, ... for every target from -1 to twice the length, lengths 1 to 17, options insertion: the index and every pair the comparator received.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

func probe_Foundation_NSArray_i13_sweep_distinct_insertion(_ r: Recorder) {
    var out: [String: [Int]] = [:]
    func record(_ a: NSArray, _ off: Int, _ tag: Int, _ target: Int) {
        var calls: [Int] = []
        let i = a.index(of: target, inSortedRange: NSRange(location: off, length: a.count - off), options: .insertionIndex, usingComparator: { x, y in
            let p = (x as! NSNumber).intValue
            let q = (y as! NSNumber).intValue
            calls.append(p)
            calls.append(q)
            return p < q ? .orderedAscending : (p > q ? .orderedDescending : .orderedSame)
        })
        out["\(tag)/\(off)/\(target)"] = [i == NSNotFound ? -1 : i] + calls
    }
    for n in 1...17 {
        for off in [0, 3] {
            let a = nums(Array(repeating: -100, count: off) + (0..<n).map { $0 * 2 })
            for t in -1...(2 * n) {
                record(a, off, n, t)
            }
        }
    }
    r.record("traces", out)
}
