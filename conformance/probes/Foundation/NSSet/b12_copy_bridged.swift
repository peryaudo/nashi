// SPDX-License-Identifier: Apache-2.0
// B12: copy() of a set bridged from a Swift set: whether it is the same object, and its count.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_b12_copy_bridged(_ r: Recorder) {
    let v: Set<String> = ["a", "b"]
    let s = v as NSSet
    let c = s.copy()
    r.record("identical", (c as AnyObject) === s)
    r.record("count", (c as? NSSet)?.count ?? -1)
}
