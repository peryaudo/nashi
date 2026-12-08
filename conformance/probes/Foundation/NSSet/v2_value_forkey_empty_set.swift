// SPDX-License-Identifier: Apache-2.0
// V2: value(forKey:) on an empty set: class and count.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_v2_value_forkey_empty_set(_ r: Recorder) {
    let v = NSSet().value(forKey: "k")
    r.record("is_nsset", v is NSSet)
    r.record("count", (v as? NSSet)?.count ?? -1)
}
