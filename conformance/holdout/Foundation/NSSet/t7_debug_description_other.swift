// SPDX-License-Identifier: Apache-2.0
// T7: debugDescription of a set of one number: whether it equals description; the text where it does not.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSNumber members.
private func nset(_ a: [Int]) -> NSSet { NSSet(array: a.map { NSNumber(value: $0) }) }

func probe_Foundation_NSSet_t7_debug_description_other(_ r: Recorder) {
    let s = nset([4])
    let t = s.debugDescription
    r.record("equal", t == s.description)
    r.record("text", t == s.description ? nil : t)
}
