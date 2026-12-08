// SPDX-License-Identifier: Apache-2.0
// V5: value(forKey: zzz) on an empty set, where no member is asked: the class and count.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_v5_value_forkey_unknown_empty(_ r: Recorder) {
    let v = NSSet().value(forKey: "zzz")
    r.record("is_nsset", v is NSSet)
    r.record("count", (v as? NSSet)?.count ?? -1)
}
