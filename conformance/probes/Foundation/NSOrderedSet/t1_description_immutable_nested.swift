// SPDX-License-Identifier: Apache-2.0
// T1: description of an NSOrderedSet (nested).
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_t1_description_immutable_nested(_ r: Recorder) {
    let s = NSOrderedSet(array: [NSArray(array: ["x"]), "a b"])
    let d = s.description
    r.record("text", d)
    r.record("utf16", d.utf16.map { Int($0) })
}
