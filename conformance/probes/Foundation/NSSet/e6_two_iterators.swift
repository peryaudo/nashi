// SPDX-License-Identifier: Apache-2.0
// E6: two iterators of one set advanced in turn: the elements each gives.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_e6_two_iterators(_ r: Recorder) {
    let s = sset(["a", "b", "c"])
    var i = s.makeIterator()
    var j = s.makeIterator()
    var ni = 0
    var nj = 0
    var going = true
    while going {
        going = false
        if i.next() != nil { ni += 1; going = true }
        if j.next() != nil { nj += 1; going = true }
    }
    r.record("first", ni)
    r.record("second", nj)
}
