// SPDX-License-Identifier: Apache-2.0
// R2: a secure keyed archive of an NSMutableDictionary unarchived: whether the result is an NSMutableDictionary.
import Foundation
import ProbeKit

/// A mutable dictionary filled with setObject(_:forKey:) from NSString keys, in the order given.
private func mutable(_ pairs: [(String, Any)]) -> NSMutableDictionary {
    let m = NSMutableDictionary()
    for (k, v) in pairs { m.setObject(v, forKey: NSString(string: k)) }
    return m
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_r2_mutable_kept(_ r: Recorder) {
    let m = mutable([("a", num(1)), ("b", str("x"))])
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: m, requiringSecureCoding: true)
        let back = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSDictionary.self, NSString.self, NSNumber.self], from: data)
        r.record("threw", false)
        r.record("equal", (back as? NSDictionary)?.isEqual(m) ?? false)
        r.record("is_mutable", (back as AnyObject?)?.isKind(of: NSMutableDictionary.self) ?? false)
    } catch {
        r.record("threw", true)
    }
}
