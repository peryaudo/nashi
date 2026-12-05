// SPDX-License-Identifier: Apache-2.0
// V3: setValue("z", forKey: "q") on three NSMutableDictionary elements, then setValue(nil, forKey: "q").
import Foundation
import ProbeKit

func probe_Foundation_NSArray_v3_setValue_mutable_dictionaries_other(_ r: Recorder) {
    let ds = [NSMutableDictionary(), NSMutableDictionary(), NSMutableDictionary()]
    let a = NSMutableArray(array: ds)
    a.setValue("z", forKey: "q")
    r.record("after_set", ds.map { $0.object(forKey: "q") as? String })
    a.setValue(nil, forKey: "q")
    r.record("still_has_key", ds.map { $0.object(forKey: "q") != nil })
}
