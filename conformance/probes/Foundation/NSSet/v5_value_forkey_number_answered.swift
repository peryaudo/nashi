// SPDX-License-Identifier: Apache-2.0
// V5: value(forKey: intValue) on a set of one NSNumber, a key the member answers: the class, count and members.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSSet_v5_value_forkey_number_answered(_ r: Recorder) {
    let s = NSSet(array: [num(1)])
    let v = s.value(forKey: "intValue")
    r.record("is_nsset", v is NSSet)
    let members = ((v as? NSSet)?.allObjects ?? []).compactMap { ($0 as? NSNumber)?.intValue }.sorted()
    r.record("members", members)
}
