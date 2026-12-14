// SPDX-License-Identifier: Apache-2.0
// R5: an archive of an immutable dictionary inside a mutable one inside the root, unarchived: what stays mutable.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_r5_nested_mutability_other(_ r: Recorder) {
    let low = NSDictionary(object: str("w"), forKey: str("j"))
    let mid = NSMutableDictionary()
    mid.setObject(low, forKey: str("low"))
    let still = NSDictionary(object: str("u"), forKey: str("i"))
    let m = NSMutableDictionary()
    m.setObject(mid, forKey: str("mid"))
    m.setObject(still, forKey: str("still"))
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: m, requiringSecureCoding: true)
        let back = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSDictionary.self, NSString.self], from: data) as? NSDictionary
        r.record("threw", false)
        let mid = back?.object(forKey: str("mid")) as AnyObject?
        r.record("mid_is_mutable", mid?.isKind(of: NSMutableDictionary.self) ?? false)
        let still = back?.object(forKey: str("still")) as AnyObject?
        r.record("still_is_mutable", still?.isKind(of: NSMutableDictionary.self) ?? false)
    } catch {
        r.record("threw", true)
    }
}
