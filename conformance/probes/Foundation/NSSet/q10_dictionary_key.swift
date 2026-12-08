// SPDX-License-Identifier: Apache-2.0
// Q10: an NSDictionary with an NSSet key looked up with an equal NSSet that is another object.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_q10_dictionary_key(_ r: Recorder) {
    let k1 = sset(["a", "b"])
    let k2 = sset(["a", "b"])
    let d = NSDictionary(object: num(1), forKey: k1)
    r.record("found", d.object(forKey: k2) != nil)
}
