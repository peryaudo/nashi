// SPDX-License-Identifier: Apache-2.0
// E5: an enumerator of a set of five numbers made inside a scope: answers outside the scope.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSSet_e5_enumerator_outlives_set_other(_ r: Recorder) {
    func make() -> NSEnumerator {
        let s = NSSet(array: [num(1), num(2), num(3), num(4), num(5)])
        return s.objectEnumerator()
    }
    let e = make()
    var n = 0
    while e.nextObject() != nil { n += 1 }
    r.record("answers", n)
}
