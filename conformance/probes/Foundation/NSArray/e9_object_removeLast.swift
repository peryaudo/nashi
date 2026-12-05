// SPDX-License-Identifier: Apache-2.0
// E9: objectEnumerator() of an NSMutableArray of three, one nextObject() taken, then m.removeLastObject(), then nextObject() until nil or 100 turns. May end the process.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

func probe_Foundation_NSArray_e9_object_removeLast(_ r: Recorder) {
    let m = mstrs(["a", "b", "c"])
    let e = m.objectEnumerator()
    var returned = 0
    if e.nextObject() != nil { returned += 1 }
    m.removeLastObject()
    var turns = 0
    while turns < 100, e.nextObject() != nil {
        returned += 1
        turns += 1
    }
    r.record("returned", returned)
}
