// SPDX-License-Identifier: Apache-2.0
// G12: root-class members asked by key.
import Foundation
import ProbeKit

func probe_Foundation_KVC_g12_nsobject_keys(_ r: Recorder) {
    let o = NSObject()
    r.record("description_is_string", o.value(forKey: "description") is String)
    r.record("hash_equal", (o.value(forKey: "hash") as? NSNumber)?.intValue == o.hash)
    r.record("self_same", o.value(forKey: "self") as AnyObject? === o)
    r.record("is_proxy", (o.value(forKey: "isProxy") as? NSNumber)?.boolValue)
}
