// SPDX-License-Identifier: Apache-2.0
// T1: description of an NSMutableOrderedSet (nested).
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_t1_description_mutable_nested(_ r: Recorder) {
    let s = { () -> NSMutableOrderedSet in let m = NSMutableOrderedSet(); m.add(NSArray(array: ["x"])); m.add("a b"); return m }()
    let d = s.description
    r.record("text", d)
    r.record("utf16", d.utf16.map { Int($0) })
}
