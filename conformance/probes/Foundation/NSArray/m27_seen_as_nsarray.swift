// SPDX-License-Identifier: Apache-2.0
// M27: an NSMutableArray seen as an NSArray: after a change through m, a.count and a === m.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// Whether an element is the very object given.
private func same(_ x: Any?, _ y: AnyObject) -> Bool { (x as AnyObject?) === y }

func probe_Foundation_NSArray_m27_seen_as_nsarray(_ r: Recorder) {
    let m = mstrs(["a", "b"])
    let a: NSArray = m
    m.add("c")
    r.record("count", a.count)
    r.record("same", a === m)
}
