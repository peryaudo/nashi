// SPDX-License-Identifier: Apache-2.0
// M2: setValue(_:forKey:) with a string value for a new key on an empty dictionary: the count and the value.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_m2_setValue_new_other(_ r: Recorder) {
    let m = NSMutableDictionary()
    m.setValue(str("w"), forKey: "key")
    r.record("count", m.count)
    r.record("value", m.object(forKey: str("key")) as? String)
}
