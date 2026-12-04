// SPDX-License-Identifier: Apache-2.0
// Y3: an NSMutableString key appended to after setObject(_:forKey:): lookups by the old and new text, the stored key's text and class.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_y3_mutable_string_key(_ r: Recorder) {
    let key = NSMutableString(string: "ab")
    let m = NSMutableDictionary()
    m.setObject(num(1), forKey: key)
    key.append("c")
    r.record("found_ab", m.object(forKey: str("ab")) != nil)
    r.record("found_abc", m.object(forKey: str("abc")) != nil)
    let stored = m.allKeys.first as AnyObject?
    r.record("stored_text", stored as? String)
    r.record("stored_is_mutable", stored?.isKind(of: NSMutableString.self) ?? false)
}
