// SPDX-License-Identifier: Apache-2.0
// V1: an NSMutableString value appended to after setObject(_:forKey:): the text read back, and its identity.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_v1_mutable_string_value_other(_ r: Recorder) {
    let value = NSMutableString(string: "hello")
    let m = NSMutableDictionary()
    m.setObject(value, forKey: str("a"))
    value.append(" world")
    let back = m.object(forKey: str("a")) as AnyObject?
    r.record("text", back as? String)
    r.record("identical", back === value)
}
