// SPDX-License-Identifier: Apache-2.0
// E5: an enumerator made inside a scope whose set is not referenced afterwards: answers outside the scope.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_e5_enumerator_outlives_set(_ r: Recorder) {
    func make() -> NSEnumerator {
        let s = NSSet(array: ["p", "q", "r"].map { str($0) })
        return s.objectEnumerator()
    }
    let e = make()
    var n = 0
    while e.nextObject() != nil { n += 1 }
    r.record("answers", n)
}
