// SPDX-License-Identifier: Apache-2.0
// X1: one NSMutableArray of p, q through insert at 0, replaceObject at 2, exchangeObject 0 and 1, removeObject at 1, add: the contents after each step.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_x1_sequence_of_changes_other(_ r: Recorder) {
    let m = mstrs(["p", "q"])
    m.insert("r", at: 0)
    r.record("after_insert", texts(m))
    m.replaceObject(at: 2, with: "s")
    r.record("after_replace", texts(m))
    m.exchangeObject(at: 0, withObjectAt: 1)
    r.record("after_exchange", texts(m))
    m.removeObject(at: 1)
    r.record("after_remove", texts(m))
    m.add("t")
    r.record("after_add", texts(m))
}
