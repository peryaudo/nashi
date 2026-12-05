// SPDX-License-Identifier: Apache-2.0
// E14: an NSMutableArray of p, q, r enumerated by for-in, then its first removed, then enumerated again: the two contents.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

func probe_Foundation_NSArray_e14_enumerate_change_enumerate_other(_ r: Recorder) {
    let m = mstrs(["p", "q", "r"])
    var first: [String?] = []
    for x in m { first.append(x as? String) }
    m.removeObject(at: 0)
    var second: [String?] = []
    for x in m { second.append(x as? String) }
    r.record("first", first)
    r.record("second", second)
}
