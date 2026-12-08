// SPDX-License-Identifier: Apache-2.0
// B14: copyItems: true on a cast set of an NSMutableDictionary with two keys: the class of the copy and whether it is the original; the copy is then changed.
import Foundation
import ProbeKit

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

/// Whether two values are one object.
private func same(_ a: Any?, _ b: Any?) -> Bool {
    guard let a, let b else { return false }
    return (a as AnyObject) === (b as AnyObject)
}

func probe_Foundation_NSSet_b14_dictionary_member_copyitems_two(_ r: Recorder) {
    let d = NSMutableDictionary(dictionary: ["a": NSNumber(value: 1), "b": NSNumber(value: 2)])
    let src = NSSet(array: [d])
    let s = NSSet(set: src as! Set<AnyHashable>, copyItems: true)
    let first = s.anyObject()
    r.record("is_nsmutabledictionary", kind(first, NSMutableDictionary.self))
    r.record("is_original", same(first, d))
    d["c"] = NSNumber(value: 3)
    r.record("copy_count_after_change", (first as? NSDictionary)?.count ?? -1)
}
