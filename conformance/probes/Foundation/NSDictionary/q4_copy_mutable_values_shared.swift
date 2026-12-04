// SPDX-License-Identifier: Apache-2.0
// Q4: copy() of an NSMutableDictionary: whether its values are the original's value objects.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_q4_copy_mutable_values_shared(_ r: Recorder) {
    let value = NSMutableString(string: "v")
    let m = NSMutableDictionary()
    m.setObject(value, forKey: str("a"))
    let c = m.copy() as! NSDictionary
    r.record("identical", (c.object(forKey: str("a")) as AnyObject?) === value)
}
