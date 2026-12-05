// SPDX-License-Identifier: Apache-2.0
// X8: the Swift [Any] got from m as! [Any] iterated by for-in while each turn appends to m: the turns and m's final count.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

func probe_Foundation_NSArray_x8_iterate_bridged_while_changing(_ r: Recorder) {
    let m = mstrs(["a", "b", "c"])
    let s = m as! [Any]
    var turns = 0
    for _ in s {
        turns += 1
        m.add("x")
    }
    r.record("turns", turns)
    r.record("final_count", m.count)
}
