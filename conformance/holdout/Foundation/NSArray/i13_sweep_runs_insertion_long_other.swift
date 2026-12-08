// SPDX-License-Identifier: Apache-2.0
// I12/I13 (N14): binary search for 5 on runs of fives at every start and length inside arrays of lengths 11 to 12 (1s before, 9s after), options insertion: the index and every pair the comparator received.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

func probe_Foundation_NSArray_i13_sweep_runs_insertion_long_other(_ r: Recorder) {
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
    for n in 11...12 {
        for off in [0, 3] {
            for s in 0..<n {
                for k in 1...(n - s) {
                    let a = nums(Array(repeating: -100, count: off) + Array(repeating: 1, count: s) + Array(repeating: 5, count: k) + Array(repeating: 9, count: n - s - k))
                    record(a, off, n * 100 + s * 10 + k, 5)
                }
            }
        }
    }
    r.record("traces", out)
}
