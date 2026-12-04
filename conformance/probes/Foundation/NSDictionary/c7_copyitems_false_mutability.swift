// SPDX-License-Identifier: Apache-2.0
// C7: init(dictionary:copyItems: false) of a mutable string and nested mutable dictionaries: mutability of each level, content after a change.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_c7_copyitems_false_mutability(_ r: Recorder) {
    let string = NSMutableString(string: "s")
    let deepest = NSMutableDictionary()
    let inner = NSMutableDictionary()
    inner.setObject(deepest, forKey: str("deep"))
    let source = NSMutableDictionary()
    source.setObject(string, forKey: str("string"))
    source.setObject(inner, forKey: str("inner"))
    let d = NSDictionary(dictionary: source as! [AnyHashable: Any], copyItems: false)
    let gotString = d.object(forKey: str("string")) as AnyObject
    let gotInner = d.object(forKey: str("inner")) as AnyObject
    let gotDeep = (gotInner as? NSDictionary)?.object(forKey: str("deep")) as AnyObject?
    r.record("string_is_mutable", gotString.isKind(of: NSMutableString.self))
    r.record("inner_is_mutable", gotInner.isKind(of: NSMutableDictionary.self))
    r.record("deep_is_mutable", gotDeep?.isKind(of: NSMutableDictionary.self) ?? false)
    string.append("t")
    r.record("string_after", (d.object(forKey: str("string")) as? String) ?? "?")
}
