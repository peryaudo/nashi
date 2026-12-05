// SPDX-License-Identifier: Apache-2.0
// V3: setValue("w", forKey: "j") on an immutable NSArray holding three mutable dictionaries.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_v3_setValue_immutable_receiver_other(_ r: Recorder) {
    let ds = [NSMutableDictionary(), NSMutableDictionary(), NSMutableDictionary()]
    let a = NSArray(array: ds)
    a.setValue("w", forKey: "j")
    r.record("after_set", ds.map { $0.object(forKey: "j") as? String })
    r.record("count", a.count)
    a.setValue(nil, forKey: "j")
    r.record("still_has_key", ds.map { $0.object(forKey: "j") != nil })
}
