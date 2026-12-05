// SPDX-License-Identifier: Apache-2.0
// X1: one NSMutableArray through add, insert, removeObject(at:), replaceObject, exchangeObject, removeLastObject: the contents after each step.
import Foundation
import ProbeKit

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_x1_sequence_of_changes(_ r: Recorder) {
    let m = NSMutableArray()
    m.add("a")
    m.add("b")
    m.add("c")
    r.record("after_add", texts(m))
    m.insert("x", at: 1)
    r.record("after_insert", texts(m))
    m.removeObject(at: 0)
    r.record("after_remove", texts(m))
    m.replaceObject(at: 0, with: "y")
    r.record("after_replace", texts(m))
    m.exchangeObject(at: 0, withObjectAt: 2)
    r.record("after_exchange", texts(m))
    m.removeLastObject()
    r.record("after_remove_last", texts(m))
}
