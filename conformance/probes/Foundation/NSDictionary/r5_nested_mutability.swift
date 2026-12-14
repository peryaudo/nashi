// SPDX-License-Identifier: Apache-2.0
// R5: a secure keyed archive of nested dictionaries unarchived: whether the mutable and the immutable inner one are mutable.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_r5_nested_mutability(_ r: Recorder) {
    let inner = NSMutableDictionary()
    inner.setObject(str("v"), forKey: str("k"))
    let plain = NSDictionary(object: str("v"), forKey: str("k"))
    let m = NSMutableDictionary()
    m.setObject(inner, forKey: str("inner"))
    m.setObject(plain, forKey: str("plain"))
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: m, requiringSecureCoding: true)
        let back = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSDictionary.self, NSString.self], from: data) as? NSDictionary
        r.record("threw", false)
        let inner = back?.object(forKey: str("inner")) as AnyObject?
        r.record("inner_is_mutable", inner?.isKind(of: NSMutableDictionary.self) ?? false)
        let plain = back?.object(forKey: str("plain")) as AnyObject?
        r.record("plain_is_mutable", plain?.isKind(of: NSMutableDictionary.self) ?? false)
    } catch {
        r.record("threw", true)
    }
}
