// SPDX-License-Identifier: Apache-2.0
// V4: setValue(w, forKey: q) on a set of three NSMutableDictionaries: the value of q in each.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_v4_setvalue_seven_other(_ r: Recorder) {
    let ds = [NSMutableDictionary(), NSMutableDictionary(), NSMutableDictionary()]
    let s = NSSet(array: ds)
    s.setValue("w", forKey: "q")
    r.record("values", ds.map { $0.object(forKey: "q") as? String })
}
